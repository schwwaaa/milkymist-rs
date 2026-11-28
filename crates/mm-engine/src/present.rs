//! Draw an engine's screen buffer into a window surface.
//!
//! The engine renders into a storage buffer at the window's pixel size; the
//! presenter copies it to the swap chain with a full-screen triangle
//! (`shaders/present.wgsl`), expanding RGB565 the way the Milkymist's VGA
//! output did. It can also show two engines side by side (A/B comparison,
//! e.g. 512² on the left and 2048² on the right).

use crate::gpu::{EngineError, GpuEngine};

#[repr(C)]
#[derive(Clone, Copy, bytemuck::Pod, bytemuck::Zeroable)]
struct PresentParams {
    width: u32,
    height: u32,
    split: u32,
    /// bit 0 sRGB surface, bit 1 screen A deep, bit 2 screen B deep.
    flags: u32,
}

/// Owns a configured surface and the present pipeline.
pub struct Presenter {
    surface: wgpu::Surface<'static>,
    config: wgpu::SurfaceConfiguration,
    pipeline: wgpu::RenderPipeline,
    params: wgpu::Buffer,
    srgb: bool,
}

impl Presenter {
    /// Configure `surface` for `device` at `width × height`.
    /// Prefers a non-sRGB format so pixel values reach the display
    /// unchanged; vsync (`Fifo`) is used to avoid tearing.
    pub fn new(
        device: &wgpu::Device,
        adapter: &wgpu::Adapter,
        surface: wgpu::Surface<'static>,
        width: u32,
        height: u32,
    ) -> Result<Self, EngineError> {
        let caps = surface.get_capabilities(adapter);
        let format = caps
            .formats
            .iter()
            .copied()
            .find(|f| !f.is_srgb())
            .or_else(|| caps.formats.first().copied())
            .ok_or_else(|| EngineError::Surface("surface reports no formats".into()))?;
        let config = wgpu::SurfaceConfiguration {
            usage: wgpu::TextureUsages::RENDER_ATTACHMENT,
            format,
            width: width.max(1),
            height: height.max(1),
            present_mode: wgpu::PresentMode::Fifo,
            desired_maximum_frame_latency: 2,
            alpha_mode: caps
                .alpha_modes
                .first()
                .copied()
                .unwrap_or(wgpu::CompositeAlphaMode::Auto),
            view_formats: vec![],
        };
        surface.configure(device, &config);
        let module = device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some("present.wgsl"),
            source: wgpu::ShaderSource::Wgsl(include_str!("shaders/present.wgsl").into()),
        });
        let pipeline = device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some("present"),
            layout: None,
            vertex: wgpu::VertexState {
                module: &module,
                entry_point: Some("vs"),
                buffers: &[],
                compilation_options: Default::default(),
            },
            fragment: Some(wgpu::FragmentState {
                module: &module,
                entry_point: Some("fs"),
                targets: &[Some(wgpu::ColorTargetState {
                    format,
                    blend: None,
                    write_mask: wgpu::ColorWrites::ALL,
                })],
                compilation_options: Default::default(),
            }),
            primitive: wgpu::PrimitiveState::default(),
            depth_stencil: None,
            multisample: wgpu::MultisampleState::default(),
            multiview_mask: None,
            cache: None,
        });
        let params = device.create_buffer(&wgpu::BufferDescriptor {
            label: Some("present params"),
            size: 16,
            usage: wgpu::BufferUsages::UNIFORM | wgpu::BufferUsages::COPY_DST,
            mapped_at_creation: false,
        });
        Ok(Presenter {
            surface,
            config,
            pipeline,
            params,
            srgb: format.is_srgb(),
        })
    }

    /// Current surface size.
    pub fn size(&self) -> (u32, u32) {
        (self.config.width, self.config.height)
    }

    /// Reconfigure after the window changed size.
    pub fn resize(&mut self, device: &wgpu::Device, width: u32, height: u32) {
        let (w, h) = (width.max(1), height.max(1));
        if (w, h) == (self.config.width, self.config.height) {
            return;
        }
        self.config.width = w;
        self.config.height = h;
        self.surface.configure(device, &self.config);
    }

    /// Show `a`'s screen, or `a` left of `split` and `b` right of it.
    /// Both engines must have the surface's output size.
    pub fn present(
        &mut self,
        a: &GpuEngine,
        b: Option<(&GpuEngine, u32)>,
    ) -> Result<(), EngineError> {
        let device = a.device();
        let queue = a.queue();
        let frame = match self.surface.get_current_texture() {
            wgpu::CurrentSurfaceTexture::Success(t)
            | wgpu::CurrentSurfaceTexture::Suboptimal(t) => t,
            // Minimised or busy: skip this frame.
            wgpu::CurrentSurfaceTexture::Timeout | wgpu::CurrentSurfaceTexture::Occluded => {
                return Ok(())
            }
            wgpu::CurrentSurfaceTexture::Outdated => {
                self.surface.configure(device, &self.config);
                return Ok(());
            }
            // The caller must create a new surface and Presenter.
            wgpu::CurrentSurfaceTexture::Lost => {
                return Err(EngineError::Surface("surface lost".into()))
            }
            wgpu::CurrentSurfaceTexture::Validation => {
                return Err(EngineError::Surface("surface validation error".into()))
            }
        };
        let (w, h) = a.output_size();
        let (screen_b, split) = match b {
            Some((e, split)) if e.output_size() == (w, h) => (e.screen_buffer(), split.min(w)),
            _ => (a.screen_buffer(), 0),
        };
        let params = PresentParams {
            width: w,
            height: h,
            split,
            flags: self.srgb as u32
                | (((a.depth() == crate::pixel::Depth::Deep30) as u32) << 1)
                | ((b.is_some_and(|(e, _)| e.depth() == crate::pixel::Depth::Deep30) as u32) << 2),
        };
        queue.write_buffer(&self.params, 0, bytemuck::bytes_of(&params));
        let bind = device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: Some("present"),
            layout: &self.pipeline.get_bind_group_layout(0),
            entries: &[
                wgpu::BindGroupEntry {
                    binding: 0,
                    resource: self.params.as_entire_binding(),
                },
                wgpu::BindGroupEntry {
                    binding: 1,
                    resource: a.screen_buffer().as_entire_binding(),
                },
                wgpu::BindGroupEntry {
                    binding: 2,
                    resource: screen_b.as_entire_binding(),
                },
            ],
        });
        let view = frame
            .texture
            .create_view(&wgpu::TextureViewDescriptor::default());
        let mut encoder = device.create_command_encoder(&wgpu::CommandEncoderDescriptor {
            label: Some("present"),
        });
        {
            let mut pass = encoder.begin_render_pass(&wgpu::RenderPassDescriptor {
                label: Some("present"),
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: &view,
                    depth_slice: None,
                    resolve_target: None,
                    ops: wgpu::Operations {
                        load: wgpu::LoadOp::Clear(wgpu::Color::BLACK),
                        store: wgpu::StoreOp::Store,
                    },
                })],
                depth_stencil_attachment: None,
                timestamp_writes: None,
                occlusion_query_set: None,
                multiview_mask: None,
            });
            pass.set_pipeline(&self.pipeline);
            pass.set_bind_group(0, &bind, &[]);
            pass.draw(0..3, 0..1);
        }
        queue.submit([encoder.finish()]);
        frame.present();
        Ok(())
    }
}
