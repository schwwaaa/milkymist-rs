//! GPU engine: executes a [`FramePlan`] with wgpu compute shaders.
//!
//! Buffers hold one RGB565 pixel per `u32`:
//!
//! ```text
//! feedback[front] ─ warp + darken (tmu.wgsl) ─▶ feedback[back]
//!                   optional softening (blur.wgsl, 2 passes via `temp`)
//!                   overlay shapes, per 16×16 tile (overlay.wgsl)
//!                   jobs: camera, images ──▶ feedback[back]   (tmu.wgsl)
//!                         stretch, echo, OSD ──▶ screen       (tmu.wgsl)
//! ```
//!
//! The engine does not own a window: `screen` is a storage buffer that a
//! presenter ([`crate::present::Presenter`]) or a readback consumes. Share
//! the device with a window through [`GpuEngine::with_device`].

use crate::images::Picture;
use crate::overlay::{bin_shapes, gpu_shapes, Bins, GpuShape};
use crate::pixel::Depth;
use crate::plan::{FramePlan, Source, Target};
use crate::tmu::TmuJob;
use fnp::{MESH_CELLS, MESH_POINTS};
use std::sync::Arc;
use wgpu::util::DeviceExt;

/// Engine construction errors.
#[derive(Debug)]
pub enum EngineError {
    NoAdapter(String),
    Device(String),
    Surface(String),
    /// Feedback size must be a power of two between 256 and 8192.
    BadTexSize(u32),
    /// Requested buffers exceed what the GPU allows.
    TooLarge {
        needed: u64,
        limit: u64,
    },
}

impl std::fmt::Display for EngineError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            EngineError::NoAdapter(e) => write!(f, "no GPU adapter: {e}"),
            EngineError::Device(e) => write!(f, "could not create GPU device: {e}"),
            EngineError::Surface(e) => write!(f, "could not create window surface: {e}"),
            EngineError::BadTexSize(n) => {
                write!(f, "feedback size {n} must be a power of two in 256..=8192")
            }
            EngineError::TooLarge { needed, limit } => {
                write!(
                    f,
                    "buffer of {needed} bytes exceeds the GPU limit of {limit} bytes"
                )
            }
        }
    }
}

impl std::error::Error for EngineError {}

/// GPU-side layout of [`TmuJob`] (matches `Params` in tmu.wgsl, 80 bytes).
#[repr(C)]
#[derive(Clone, Copy, bytemuck::Pod, bytemuck::Zeroable)]
struct TmuParams {
    hcells: u32,
    vcells: u32,
    mesh_stride: u32,
    tex_w: u32,
    tex_h: u32,
    wrap: u32,
    dst_w: u32,
    dst_h: u32,
    dst_x: i32,
    dst_y: i32,
    square_w: u32,
    square_h: u32,
    brightness: u32,
    alpha: u32,
    additive: u32,
    coord_bits: u32,
    chroma: u32,
    chroma_on: u32,
    seed: u32,
    floor_b: u32,
    floor_p: u32,
    floor_k: u32,
    _pad: [u32; 2],
}

impl TmuParams {
    fn new(j: &TmuJob, depth: Depth, seed: u32) -> Self {
        TmuParams {
            hcells: j.hcells,
            vcells: j.vcells,
            mesh_stride: j.mesh_stride,
            tex_w: j.tex_w,
            tex_h: j.tex_h,
            wrap: j.wrap as u32,
            dst_w: j.dst_w,
            dst_h: j.dst_h,
            dst_x: j.dst_x,
            dst_y: j.dst_y,
            square_w: j.square_w,
            square_h: j.square_h,
            brightness: j.brightness,
            alpha: j.alpha,
            additive: j.additive as u32,
            coord_bits: j.coord_bits(),
            chroma: j.chroma_key.map_or(0, |k| depth.from_565(k)),
            chroma_on: j.chroma_key.is_some() as u32,
            seed,
            floor_b: j.hw_floor[0],
            floor_p: j.hw_floor[1],
            floor_k: j.hw_floor[2],
            _pad: [0; 2],
        }
    }
}

/// Uniform + vertex buffers for one TMU job position.
struct JobSlot {
    params: wgpu::Buffer,
    vertices: wgpu::Buffer,
}

/// A picture uploaded to the GPU.
struct Pic {
    pixels: wgpu::Buffer,
    width: u32,
    height: u32,
}

/// Uniforms of blur.wgsl.
#[repr(C)]
#[derive(Clone, Copy, bytemuck::Pod, bytemuck::Zeroable)]
struct BlurParams {
    n: u32,
    radius: u32,
    horizontal: u32,
    _pad: u32,
}

const MESH_BYTES: u64 = (MESH_POINTS * MESH_POINTS * 8) as u64;
const MAX_KERNEL: usize = 63;

/// The wgpu feedback engine.
pub struct GpuEngine {
    device: Arc<wgpu::Device>,
    queue: Arc<wgpu::Queue>,
    adapter_info: Option<wgpu::AdapterInfo>,
    texsize: u32,
    out_w: u32,
    out_h: u32,
    tmu_pipeline: wgpu::ComputePipeline,
    overlay_pipeline: wgpu::ComputePipeline,
    blur_pipeline: wgpu::ComputePipeline,
    feedback: [wgpu::Buffer; 2],
    temp: wgpu::Buffer,
    screen: wgpu::Buffer,
    warp: JobSlot,
    /// Smooth mode's in-between warp (see `render_between`).
    between: JobSlot,
    warp_bind: [wgpu::BindGroup; 2],
    blur_params: [wgpu::Buffer; 2],
    blur_weights: wgpu::Buffer,
    overlay_params: wgpu::Buffer,
    /// Overlay shapes, tile offsets, tile items, active tiles (see
    /// overlay.wgsl), each with its capacity in bytes.
    overlay_bufs: [(wgpu::Buffer, u64); 4],
    overlay_shapes: Vec<GpuShape>,
    overlay_bins: Bins,
    overlay_bind: [Option<wgpu::BindGroup>; 2],
    depth: Depth,
    jobs: Vec<JobSlot>,
    images: Vec<Option<Pic>>,
    video: Option<Pic>,
    osd: Option<Pic>,
    /// Index of the buffer holding the latest frame.
    front: usize,
}

fn storage_buffer(device: &wgpu::Device, label: &str, size: u64) -> wgpu::Buffer {
    device.create_buffer(&wgpu::BufferDescriptor {
        label: Some(label),
        size: size.max(4),
        usage: wgpu::BufferUsages::STORAGE
            | wgpu::BufferUsages::COPY_DST
            | wgpu::BufferUsages::COPY_SRC,
        mapped_at_creation: false,
    })
}

fn job_slot(device: &wgpu::Device, label: &str, vertex_bytes: u64) -> JobSlot {
    JobSlot {
        params: device.create_buffer(&wgpu::BufferDescriptor {
            label: Some(&format!("{label} params")),
            size: std::mem::size_of::<TmuParams>() as u64,
            usage: wgpu::BufferUsages::UNIFORM | wgpu::BufferUsages::COPY_DST,
            mapped_at_creation: false,
        }),
        vertices: device.create_buffer(&wgpu::BufferDescriptor {
            label: Some(&format!("{label} vertices")),
            size: vertex_bytes,
            usage: wgpu::BufferUsages::STORAGE | wgpu::BufferUsages::COPY_DST,
            mapped_at_creation: false,
        }),
    }
}

impl GpuEngine {
    /// Create a headless engine with its own device (high-performance GPU,
    /// any primary backend: Metal on macOS, Vulkan/DX12 elsewhere).
    pub fn headless(texsize: u32, out_w: u32, out_h: u32) -> Result<Self, EngineError> {
        Self::headless_depth(texsize, out_w, out_h, Depth::Rgb565)
    }

    /// [`Self::headless`] in a given pixel format.
    pub fn headless_depth(
        texsize: u32,
        out_w: u32,
        out_h: u32,
        depth: Depth,
    ) -> Result<Self, EngineError> {
        pollster::block_on(async {
            let instance = wgpu::Instance::new(wgpu::InstanceDescriptor {
                backends: wgpu::Backends::PRIMARY,
                ..wgpu::InstanceDescriptor::new_without_display_handle()
            });
            let adapter = instance
                .request_adapter(&wgpu::RequestAdapterOptions {
                    power_preference: wgpu::PowerPreference::HighPerformance,
                    compatible_surface: None,
                    force_fallback_adapter: false,
                })
                .await
                .map_err(|e| EngineError::NoAdapter(e.to_string()))?;
            let (device, queue) = Self::request_device(&adapter).await?;
            let mut engine = Self::with_device_depth(
                Arc::new(device),
                Arc::new(queue),
                texsize,
                out_w,
                out_h,
                depth,
            )?;
            engine.adapter_info = Some(adapter.get_info());
            Ok(engine)
        })
    }

    /// Request a device with the limits the engine needs.
    pub async fn request_device(
        adapter: &wgpu::Adapter,
    ) -> Result<(wgpu::Device, wgpu::Queue), EngineError> {
        adapter
            .request_device(&wgpu::DeviceDescriptor {
                label: Some("milkymist engine"),
                required_features: wgpu::Features::empty(),
                required_limits: Self::required_limits(adapter),
                memory_hints: wgpu::MemoryHints::Performance,
                ..Default::default()
            })
            .await
            .map_err(|e| EngineError::Device(e.to_string()))
    }

    /// Limits to request: defaults, but with the adapter's maximum buffer
    /// sizes (needed for 4096² and 8192² feedback).
    pub fn required_limits(adapter: &wgpu::Adapter) -> wgpu::Limits {
        let a = adapter.limits();
        wgpu::Limits {
            max_storage_buffer_binding_size: a.max_storage_buffer_binding_size,
            max_buffer_size: a.max_buffer_size,
            ..wgpu::Limits::default()
        }
    }

    fn check_size(device: &wgpu::Device, bytes: u64) -> Result<(), EngineError> {
        let limit = device.limits().max_storage_buffer_binding_size;
        if bytes > limit {
            Err(EngineError::TooLarge {
                needed: bytes,
                limit,
            })
        } else {
            Ok(())
        }
    }

    /// Create an engine on an existing device (e.g. the one driving a window).
    pub fn with_device(
        device: Arc<wgpu::Device>,
        queue: Arc<wgpu::Queue>,
        texsize: u32,
        out_w: u32,
        out_h: u32,
    ) -> Result<Self, EngineError> {
        Self::with_device_depth(device, queue, texsize, out_w, out_h, Depth::Rgb565)
    }

    /// [`Self::with_device`] in a given pixel format (fixed for the engine's
    /// lifetime: create a new engine to switch).
    pub fn with_device_depth(
        device: Arc<wgpu::Device>,
        queue: Arc<wgpu::Queue>,
        texsize: u32,
        out_w: u32,
        out_h: u32,
        depth: Depth,
    ) -> Result<Self, EngineError> {
        if !texsize.is_power_of_two() || !(256..=8192).contains(&texsize) {
            return Err(EngineError::BadTexSize(texsize));
        }
        let feedback_bytes = (texsize as u64).pow(2) * 4;
        Self::check_size(&device, feedback_bytes)?;
        Self::check_size(&device, out_w as u64 * out_h as u64 * 4)?;

        // Every compute shader gets the pixel-format prelude; DEEP selects
        // 10/10/10 instead of RGB565 at pipeline creation.
        let module = |label, src: &'static str| {
            device.create_shader_module(wgpu::ShaderModuleDescriptor {
                label: Some(label),
                source: wgpu::ShaderSource::Wgsl(
                    format!("{}\n{}", include_str!("shaders/pixel.wgsl"), src).into(),
                ),
            })
        };
        let constants = [("DEEP", if depth == Depth::Deep30 { 1.0 } else { 0.0 })];
        let pipeline = |label, m: &wgpu::ShaderModule| {
            device.create_compute_pipeline(&wgpu::ComputePipelineDescriptor {
                label: Some(label),
                layout: None,
                module: m,
                entry_point: Some("main"),
                compilation_options: wgpu::PipelineCompilationOptions {
                    constants: &constants,
                    ..Default::default()
                },
                cache: None,
            })
        };
        let tmu_pipeline = pipeline("tmu", &module("tmu.wgsl", include_str!("shaders/tmu.wgsl")));
        let overlay_pipeline = pipeline(
            "overlay",
            &module("overlay.wgsl", include_str!("shaders/overlay.wgsl")),
        );
        let blur_pipeline = pipeline(
            "blur",
            &module("blur.wgsl", include_str!("shaders/blur.wgsl")),
        );

        let feedback = [
            storage_buffer(&device, "feedback A", feedback_bytes),
            storage_buffer(&device, "feedback B", feedback_bytes),
        ];
        let temp = storage_buffer(&device, "soften temp", feedback_bytes);
        let screen = storage_buffer(&device, "screen", out_w as u64 * out_h as u64 * 4);

        let warp = job_slot(&device, "warp", MESH_BYTES);
        let between = job_slot(&device, "between", MESH_BYTES);
        let tmu_layout = tmu_pipeline.get_bind_group_layout(0);
        let warp_bind = [0usize, 1].map(|k| {
            device.create_bind_group(&wgpu::BindGroupDescriptor {
                label: Some("warp"),
                layout: &tmu_layout,
                entries: &[
                    wgpu::BindGroupEntry {
                        binding: 0,
                        resource: warp.params.as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 1,
                        resource: warp.vertices.as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 2,
                        resource: feedback[k].as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 3,
                        resource: feedback[1 - k].as_entire_binding(),
                    },
                ],
            })
        });
        let uniform = |label| {
            device.create_buffer(&wgpu::BufferDescriptor {
                label: Some(label),
                size: 16,
                usage: wgpu::BufferUsages::UNIFORM | wgpu::BufferUsages::COPY_DST,
                mapped_at_creation: false,
            })
        };
        let blur_params = [uniform("blur h"), uniform("blur v")];
        let blur_weights = storage_buffer(&device, "blur weights", (MAX_KERNEL * 4) as u64);
        let overlay_params = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
            label: Some("overlay params"),
            contents: &[0u8; 16],
            usage: wgpu::BufferUsages::UNIFORM | wgpu::BufferUsages::COPY_DST,
        });
        let overlay_bufs = [
            "overlay shapes",
            "tile offsets",
            "tile items",
            "active tiles",
        ]
        .map(|l| (storage_buffer(&device, l, 16), 16u64));

        let mut engine = GpuEngine {
            device,
            queue,
            adapter_info: None,
            texsize,
            out_w,
            out_h,
            tmu_pipeline,
            overlay_pipeline,
            blur_pipeline,
            feedback,
            temp,
            screen,
            warp,
            between,
            warp_bind,
            blur_params,
            blur_weights,
            overlay_params,
            overlay_bufs,
            overlay_shapes: Vec::new(),
            overlay_bins: Bins::default(),
            overlay_bind: [None, None],
            depth,
            jobs: Vec::new(),
            images: Vec::new(),
            video: None,
            osd: None,
            front: 0,
        };
        engine.ensure_overlay_capacity([64 * 1024, 64 * 1024, 64 * 1024, 64 * 1024]);
        Ok(engine)
    }

    /// The pixel format.
    pub fn depth(&self) -> Depth {
        self.depth
    }

    /// Grow the overlay buffers to at least `bytes` each; rebuild the bind
    /// groups if any buffer was replaced.
    fn ensure_overlay_capacity(&mut self, bytes: [u64; 4]) {
        let mut changed = self.overlay_bind[0].is_none();
        for (k, need) in bytes.into_iter().enumerate() {
            let need = need.max(16);
            if need > self.overlay_bufs[k].1 {
                let size = need.next_power_of_two();
                self.overlay_bufs[k] = (storage_buffer(&self.device, "overlay", size), size);
                changed = true;
            }
        }
        if !changed {
            return;
        }
        let layout = self.overlay_pipeline.get_bind_group_layout(0);
        for (i, slot) in self.overlay_bind.iter_mut().enumerate() {
            let b = &self.overlay_bufs;
            *slot = Some(self.device.create_bind_group(&wgpu::BindGroupDescriptor {
                label: Some("overlay"),
                layout: &layout,
                entries: &[
                    wgpu::BindGroupEntry {
                        binding: 0,
                        resource: self.overlay_params.as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 1,
                        resource: b[0].0.as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 2,
                        resource: self.feedback[i].as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 3,
                        resource: b[1].0.as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 4,
                        resource: b[2].0.as_entire_binding(),
                    },
                    wgpu::BindGroupEntry {
                        binding: 5,
                        resource: b[3].0.as_entire_binding(),
                    },
                ],
            }));
        }
    }

    fn upload(&self, label: &str, pic: &Picture) -> Pic {
        let pixels = self
            .device
            .create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: Some(label),
                contents: bytemuck::cast_slice(&pic.pixels_in(self.depth)),
                usage: wgpu::BufferUsages::STORAGE | wgpu::BufferUsages::COPY_DST,
            });
        Pic {
            pixels,
            width: pic.width,
            height: pic.height,
        }
    }

    fn replace(&self, slot: &mut Option<Pic>, label: &str, pic: &Picture) {
        match slot {
            Some(p) if p.width == pic.width && p.height == pic.height => {
                self.queue.write_buffer(
                    &p.pixels,
                    0,
                    bytemuck::cast_slice(&pic.pixels_in(self.depth)),
                );
            }
            _ => *slot = Some(self.upload(label, pic)),
        }
    }

    /// Upload the patch's images, by 0-based index (`None` = not loaded).
    pub fn set_images(&mut self, images: &[Option<Picture>]) {
        self.images = images
            .iter()
            .enumerate()
            .map(|(i, p)| p.as_ref().map(|p| self.upload(&format!("image {i}"), p)))
            .collect();
    }

    /// Upload this frame's camera field (normally 720×288).
    pub fn set_video_frame(&mut self, frame: &Picture) {
        let mut v = self.video.take();
        self.replace(&mut v, "video", frame);
        self.video = v;
    }

    /// Upload the OSD picture.
    pub fn set_osd(&mut self, picture: &Picture) {
        let mut o = self.osd.take();
        self.replace(&mut o, "osd", picture);
        self.osd = o;
    }

    /// Change the screen size. The caller must also update the planner
    /// ([`crate::Planner::set_output`]).
    pub fn set_output_size(&mut self, w: u32, h: u32) -> Result<(), EngineError> {
        let (w, h) = (w.max(1), h.max(1));
        if (w, h) == (self.out_w, self.out_h) {
            return Ok(());
        }
        Self::check_size(&self.device, w as u64 * h as u64 * 4)?;
        self.screen = storage_buffer(&self.device, "screen", w as u64 * h as u64 * 4);
        self.out_w = w;
        self.out_h = h;
        Ok(())
    }

    /// Feedback image size in texels.
    pub fn texsize(&self) -> u32 {
        self.texsize
    }

    /// Screen size in pixels.
    pub fn output_size(&self) -> (u32, u32) {
        (self.out_w, self.out_h)
    }

    /// Adapter description, when the engine created its own device.
    pub fn adapter_info(&self) -> Option<&wgpu::AdapterInfo> {
        self.adapter_info.as_ref()
    }

    /// Record which adapter the shared device came from (for display).
    pub fn set_adapter_info(&mut self, info: wgpu::AdapterInfo) {
        self.adapter_info = Some(info);
    }

    pub fn device(&self) -> &Arc<wgpu::Device> {
        &self.device
    }

    pub fn queue(&self) -> &Arc<wgpu::Queue> {
        &self.queue
    }

    /// The screen buffer (RGB565 per `u32`, `out_w × out_h`), for presenters.
    pub fn screen_buffer(&self) -> &wgpu::Buffer {
        &self.screen
    }

    fn tmu_bind(&self, slot: &JobSlot, src: &wgpu::Buffer, dst: &wgpu::Buffer) -> wgpu::BindGroup {
        self.device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: Some("tmu job"),
            layout: &self.tmu_pipeline.get_bind_group_layout(0),
            entries: &[
                wgpu::BindGroupEntry {
                    binding: 0,
                    resource: slot.params.as_entire_binding(),
                },
                wgpu::BindGroupEntry {
                    binding: 1,
                    resource: slot.vertices.as_entire_binding(),
                },
                wgpu::BindGroupEntry {
                    binding: 2,
                    resource: src.as_entire_binding(),
                },
                wgpu::BindGroupEntry {
                    binding: 3,
                    resource: dst.as_entire_binding(),
                },
            ],
        })
    }

    fn dispatch_tmu(
        &self,
        encoder: &mut wgpu::CommandEncoder,
        label: &str,
        bind: &wgpu::BindGroup,
        job: &TmuJob,
    ) {
        let mut pass = encoder.begin_compute_pass(&wgpu::ComputePassDescriptor {
            label: Some(label),
            ..Default::default()
        });
        pass.set_pipeline(&self.tmu_pipeline);
        pass.set_bind_group(0, bind, &[]);
        let w = job.hcells * job.square_w;
        let h = job.vcells * job.square_h;
        pass.dispatch_workgroups(w.div_ceil(8), h.div_ceil(8), 1);
    }

    /// Render one frame and submit it to the GPU.
    pub fn render(&mut self, plan: &FramePlan) {
        let n = self.texsize;
        let cell = n / MESH_CELLS as u32;
        let src = self.front;
        let dst = 1 - src;

        let warp = TmuJob {
            hcells: MESH_CELLS as u32,
            vcells: MESH_CELLS as u32,
            mesh_stride: MESH_POINTS as u32,
            tex_w: n,
            tex_h: n,
            wrap: plan.wrap,
            dst_w: n,
            dst_h: n,
            dst_x: 0,
            dst_y: 0,
            square_w: cell,
            square_h: cell,
            brightness: plan.brightness,
            hw_floor: plan.hw_floor,
            alpha: 63,
            additive: false,
            chroma_key: None,
        };
        self.queue.write_buffer(
            &self.warp.params,
            0,
            bytemuck::bytes_of(&TmuParams::new(&warp, plan.depth, plan.seed)),
        );
        self.queue
            .write_buffer(&self.warp.vertices, 0, bytemuck::cast_slice(&plan.mesh));

        debug_assert_eq!(plan.depth, self.depth, "plan made for another pixel format");
        gpu_shapes(&plan.overlay, n, self.depth, &mut self.overlay_shapes);
        bin_shapes(&self.overlay_shapes, n, &mut self.overlay_bins);
        let active = self.overlay_bins.active.len() as u32;
        if active > 0 {
            let bins = &self.overlay_bins;
            self.ensure_overlay_capacity([
                (self.overlay_shapes.len() * 32) as u64,
                (bins.offsets.len() * 4) as u64,
                (bins.items.len() * 4) as u64,
                (bins.active.len() * 4) as u64,
            ]);
            let bins = &self.overlay_bins;
            let b = &self.overlay_bufs;
            self.queue
                .write_buffer(&b[0].0, 0, bytemuck::cast_slice(&self.overlay_shapes));
            self.queue
                .write_buffer(&b[1].0, 0, bytemuck::cast_slice(&bins.offsets));
            self.queue
                .write_buffer(&b[2].0, 0, bytemuck::cast_slice(&bins.items));
            self.queue
                .write_buffer(&b[3].0, 0, bytemuck::cast_slice(&bins.active));
            self.queue.write_buffer(
                &self.overlay_params,
                0,
                bytemuck::bytes_of(&[n, bins.tiles_x, active, 0]),
            );
        }
        while self.jobs.len() < plan.jobs.len() {
            let j = self.jobs.len();
            self.jobs
                .push(job_slot(&self.device, &format!("job {j}"), 32));
        }

        let mut encoder = self
            .device
            .create_command_encoder(&wgpu::CommandEncoderDescriptor {
                label: Some("frame"),
            });
        self.dispatch_tmu(&mut encoder, "warp", &self.warp_bind[src], &warp);

        let kernel = &plan.soften[..plan.soften.len().min(MAX_KERNEL)];
        if !kernel.is_empty() {
            let radius = (kernel.len() / 2) as u32;
            self.queue
                .write_buffer(&self.blur_weights, 0, bytemuck::cast_slice(kernel));
            let layout = self.blur_pipeline.get_bind_group_layout(0);
            for (i, (from, to)) in [
                (&self.feedback[dst], &self.temp),
                (&self.temp, &self.feedback[dst]),
            ]
            .into_iter()
            .enumerate()
            {
                let params = BlurParams {
                    n,
                    radius,
                    horizontal: (i == 0) as u32,
                    _pad: 0,
                };
                self.queue
                    .write_buffer(&self.blur_params[i], 0, bytemuck::bytes_of(&params));
                let bind = self.device.create_bind_group(&wgpu::BindGroupDescriptor {
                    label: Some("soften"),
                    layout: &layout,
                    entries: &[
                        wgpu::BindGroupEntry {
                            binding: 0,
                            resource: self.blur_params[i].as_entire_binding(),
                        },
                        wgpu::BindGroupEntry {
                            binding: 1,
                            resource: self.blur_weights.as_entire_binding(),
                        },
                        wgpu::BindGroupEntry {
                            binding: 2,
                            resource: from.as_entire_binding(),
                        },
                        wgpu::BindGroupEntry {
                            binding: 3,
                            resource: to.as_entire_binding(),
                        },
                    ],
                });
                let mut pass = encoder.begin_compute_pass(&wgpu::ComputePassDescriptor {
                    label: Some("soften"),
                    ..Default::default()
                });
                pass.set_pipeline(&self.blur_pipeline);
                pass.set_bind_group(0, &bind, &[]);
                pass.dispatch_workgroups(n.div_ceil(8), n.div_ceil(8), 1);
            }
        }

        if active > 0 {
            let mut pass = encoder.begin_compute_pass(&wgpu::ComputePassDescriptor {
                label: Some("overlay"),
                ..Default::default()
            });
            pass.set_pipeline(&self.overlay_pipeline);
            pass.set_bind_group(
                0,
                self.overlay_bind[dst].as_ref().expect("overlay bind group"),
                &[],
            );
            // One 16×16 workgroup per tile that has shapes; wrap into a
            // second dimension past the 65,535-workgroup limit.
            pass.dispatch_workgroups(active.min(65535), active.div_ceil(65535), 1);
        }

        if plan.clear_screen {
            encoder.clear_buffer(&self.screen, 0, None);
        }
        for (i, job) in plan.jobs.iter().enumerate() {
            let source = match job.source {
                Source::Feedback => Some(&self.feedback[dst]),
                Source::Video => self.video.as_ref().map(|p| &p.pixels),
                Source::Image(k) => self
                    .images
                    .get(k)
                    .and_then(|p| p.as_ref())
                    .map(|p| &p.pixels),
                Source::Osd => self.osd.as_ref().map(|p| &p.pixels),
            };
            let Some(source) = source else { continue };
            let target = match job.target {
                Target::Feedback => &self.feedback[dst],
                Target::Screen => &self.screen,
            };
            let slot = &self.jobs[i];
            self.queue.write_buffer(
                &slot.params,
                0,
                bytemuck::bytes_of(&TmuParams::new(&job.job, plan.depth, plan.seed)),
            );
            self.queue
                .write_buffer(&slot.vertices, 0, bytemuck::cast_slice(&job.quad));
            let bind = self.tmu_bind(slot, source, target);
            self.dispatch_tmu(&mut encoder, "job", &bind, &job.job);
        }
        self.queue.submit([encoder.finish()]);
        self.front = dst;
    }

    /// Smooth mode: show the latest feedback image moved part of the way
    /// toward the next one, without changing it.
    ///
    /// The feedback image itself still evolves once per original frame
    /// ([`GpuEngine::render`]), exactly as the preset was designed. Between
    /// two of those, each displayed frame warps the current feedback image
    /// by `mesh` (the next frame's warp, scaled to the fraction of the way
    /// there) and darkens it by `brightness`/`hw_floor` into a scratch
    /// image, then composes the screen from `shown`'s screen jobs (video
    /// echo, OSD…) reading that scratch image. Nothing accumulates: the next
    /// [`GpuEngine::render`] starts from the untouched feedback image.
    pub fn render_between(
        &mut self,
        shown: &FramePlan,
        mesh: &[[i32; 2]],
        brightness: u32,
        hw_floor: [u32; 3],
    ) {
        let n = self.texsize;
        let cell = n / MESH_CELLS as u32;
        let warp = TmuJob {
            hcells: MESH_CELLS as u32,
            vcells: MESH_CELLS as u32,
            mesh_stride: MESH_POINTS as u32,
            tex_w: n,
            tex_h: n,
            wrap: shown.wrap,
            dst_w: n,
            dst_h: n,
            dst_x: 0,
            dst_y: 0,
            square_w: cell,
            square_h: cell,
            brightness,
            hw_floor,
            alpha: 63,
            additive: false,
            chroma_key: None,
        };
        self.queue.write_buffer(
            &self.between.params,
            0,
            bytemuck::bytes_of(&TmuParams::new(&warp, self.depth, shown.seed)),
        );
        self.queue
            .write_buffer(&self.between.vertices, 0, bytemuck::cast_slice(mesh));
        while self.jobs.len() < shown.jobs.len() {
            let j = self.jobs.len();
            self.jobs
                .push(job_slot(&self.device, &format!("job {j}"), 32));
        }
        let mut encoder = self
            .device
            .create_command_encoder(&wgpu::CommandEncoderDescriptor {
                label: Some("between"),
            });
        let bind = self.tmu_bind(&self.between, &self.feedback[self.front], &self.temp);
        self.dispatch_tmu(&mut encoder, "between warp", &bind, &warp);
        if shown.clear_screen {
            encoder.clear_buffer(&self.screen, 0, None);
        }
        for (i, job) in shown.jobs.iter().enumerate() {
            if job.target != Target::Screen {
                continue; // drawn into the feedback once per original frame
            }
            let source = match job.source {
                Source::Feedback => Some(&self.temp),
                Source::Video => self.video.as_ref().map(|p| &p.pixels),
                Source::Image(k) => self
                    .images
                    .get(k)
                    .and_then(|p| p.as_ref())
                    .map(|p| &p.pixels),
                Source::Osd => self.osd.as_ref().map(|p| &p.pixels),
            };
            let Some(source) = source else { continue };
            let slot = &self.jobs[i];
            self.queue.write_buffer(
                &slot.params,
                0,
                bytemuck::bytes_of(&TmuParams::new(&job.job, shown.depth, shown.seed)),
            );
            self.queue
                .write_buffer(&slot.vertices, 0, bytemuck::cast_slice(&job.quad));
            let bind = self.tmu_bind(slot, source, &self.screen);
            self.dispatch_tmu(&mut encoder, "between job", &bind, &job.job);
        }
        self.queue.submit([encoder.finish()]);
    }

    /// Block until the GPU has finished all submitted work (for
    /// benchmarks; the live loop never waits).
    pub fn wait(&self) {
        self.device
            .poll(wgpu::PollType::wait_indefinitely())
            .expect("GPU poll");
    }

    fn read_buffer(&self, buffer: &wgpu::Buffer, size: u64) -> Vec<u32> {
        let staging = self.device.create_buffer(&wgpu::BufferDescriptor {
            label: Some("readback"),
            size,
            usage: wgpu::BufferUsages::MAP_READ | wgpu::BufferUsages::COPY_DST,
            mapped_at_creation: false,
        });
        let mut encoder = self
            .device
            .create_command_encoder(&wgpu::CommandEncoderDescriptor {
                label: Some("readback"),
            });
        encoder.copy_buffer_to_buffer(buffer, 0, &staging, 0, size);
        self.queue.submit([encoder.finish()]);
        let slice = staging.slice(..);
        slice.map_async(wgpu::MapMode::Read, |r| r.expect("map readback buffer"));
        self.device
            .poll(wgpu::PollType::wait_indefinitely())
            .expect("GPU poll");
        let data = bytemuck::cast_slice::<u8, u32>(&slice.get_mapped_range()).to_vec();
        staging.unmap();
        data
    }

    /// Copy the latest screen image back to the CPU (RGB565 per `u32`).
    /// Clear the output image to black (blackout). The feedback image is
    /// untouched, so the patch keeps evolving underneath.
    pub fn clear_screen(&self) {
        let mut encoder = self
            .device
            .create_command_encoder(&wgpu::CommandEncoderDescriptor {
                label: Some("blackout"),
            });
        encoder.clear_buffer(&self.screen, 0, None);
        self.queue.submit([encoder.finish()]);
    }

    pub fn read_screen(&self) -> Vec<u32> {
        self.read_buffer(&self.screen, self.out_w as u64 * self.out_h as u64 * 4)
    }

    /// Copy the latest feedback image back to the CPU (RGB565 per `u32`).
    pub fn read_feedback(&self) -> Vec<u32> {
        self.read_buffer(&self.feedback[self.front], (self.texsize as u64).pow(2) * 4)
    }
}
