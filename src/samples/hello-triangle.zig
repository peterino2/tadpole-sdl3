allocator: std.mem.Allocator,
io_context: std.Io,

start_time: std.Io.Timestamp,
last_frame_time: std.Io.Timestamp,
// fillPipeline: *sdl3.GpuGraphicsPipeline = undefined,
// linePipeline: *sdl3.GpuGraphicsPipeline = undefined,
// viewport: sdl3.GpuViewport = undefined,
scissor: gpu.Rect = .{ .x = 0, .y = 0, .w = 640, .h = 480 },

running: bool = true,
window: *sdl3.Window = undefined,
device: *gpu.GPUDevice = undefined,
shaderpath: []const u8 = undefined,
shadersuffix: []const u8 = undefined,
entrypoint: []const u8 = "main",
fragment: *gpu.GPUShader = undefined,
vertex: *gpu.GPUShader = undefined,
pipeline: *gpu.GPUGraphicsPipeline = undefined,
shaderformat: gpu.GPUShaderFormat = undefined,

colorBuffer: *gpu.GPUBuffer = undefined,
colorBufferTransfer: *gpu.GPUTransferBuffer = undefined,
totalTime: f64 = 0.0,

var stdout_buffer: [1024]u8 = undefined;

pub fn print(comptime fmt: []const u8, args: anytype) void {
    printIo(std.Options.debug_io, fmt, args);
}

pub fn printIo(io_context: std.Io, comptime fmt: []const u8, args: anytype) void {
    var stdout = std.Io.File.stdout().writer(io_context, &stdout_buffer);
    stdout.interface.print(">>> " ++ fmt ++ "\n", args) catch return;
    stdout.interface.flush() catch return;
}

pub fn create(allocator: std.mem.Allocator, io_context: std.Io) !*@This() {
    const self = try allocator.create(@This());
    const now = std.Io.Timestamp.now(io_context, .awake);
    self.* = .{
        .allocator = allocator,
        .io_context = io_context,
        .start_time = now,
        .last_frame_time = now,
    };

    return self;
}

pub fn frameStamp(self: *@This()) f64 {
    return secondsFromDuration(self.start_time.durationTo(std.Io.Timestamp.now(self.io_context, .awake)));
}

fn secondsFromDuration(duration: std.Io.Duration) f64 {
    return @as(f64, @floatFromInt(duration.toNanoseconds())) / @as(f64, @floatFromInt(std.time.ns_per_s));
}

pub fn startContext(self: *@This()) !void {
    if (!sdl3.init_api.init(.{
        .initVideo = true,
        .initGamepad = true,
    })) return error.InitFailed;

    const backend = preferredGpuBackend();
    self.window = sdl3.video.createWindow("hello-world", 640, 480, .{}).?;
    self.device = gpu.createGPUDevice(.{
        .shaderformatSpirv = true,
    }, false, backend).?;

    if (!self.device.claimWindowForGPUDevice(@ptrCast(self.window)))
        return error.UnableToClaimGpu;

    const formats = self.device.getGPUShaderFormats();

    printIo(self.io_context, "SDL Context Loaded: {}\n", .{formats});
    if (formats.shaderformatSpirv) {
        self.shaderpath = "./content/_cooked/spv"; // shaderformatSpirv
        self.shadersuffix = ".spv";
        self.shaderformat = .{ .shaderformatSpirv = true };
    } else if (formats.shaderformatMsl) {
        self.shaderpath = "./content/_cooked/msl"; // shaderformatSpirv
        self.shadersuffix = ".msl";
        self.entrypoint = "main0";
        self.shaderformat = .{ .shaderformatMsl = true };
    } else if (formats.shaderformatDxil) {
        self.shaderpath = "./content/_cooked/dxil"; // shaderformatSpirv
        self.shadersuffix = ".dxil";
        self.shaderformat = .{ .shaderformatDxil = true };
    }

    self.vertex = try self.loadShader("hello-triangle.vert", .shaderstageVertex, 0, 0, 1, 0);
    self.fragment = try self.loadShader("hello-triangle.frag", .shaderstageFragment, 0, 0, 0, 0);

    var pci = std.mem.zeroes(gpu.GPUGraphicsPipelineCreateInfo);
    pci.fragment_shader = self.fragment;
    pci.vertex_shader = self.vertex;

    pci.target_info.num_color_targets = 1;
    pci.target_info.color_target_descriptions = &[_]gpu.GPUColorTargetDescription{
        .{
            .format = self.device.getGPUSwapchainTextureFormat(@ptrCast(self.window)),
            .blend_state = std.mem.zeroes(gpu.GPUColorTargetBlendState),
        },
    };

    pci.rasterizer_state.fill_mode = .fillmodeFill;
    self.pipeline = self.device.createGPUGraphicsPipeline(&pci).?;

    self.colorBuffer = self.device.createGPUBuffer(&.{
        .usage = .{ .bufferusageVertex = true, .bufferusageGraphicsStorageRead = true },
        .size = 8192 * 2,
        .props = 0,
    }).?;

    self.colorBufferTransfer = self.device.createGPUTransferBuffer(&.{
        .usage = .transferbufferusageUpload,
        .size = 8192 * 2,
        .props = 0,
    }).?;
}

pub fn loadFileAlloc(
    io_context: std.Io,
    filename: []const u8,
    comptime alignment: ?std.mem.Alignment,
    allocator: std.mem.Allocator,
) ![]align(if (alignment) |a| a.toByteUnits() else @alignOf(u8)) u8 {
    const contents = try std.Io.Dir.cwd().readFileAlloc(io_context, filename, allocator, .limited(128 * 1024 * 1024));
    defer allocator.free(contents);

    const buffer = try allocator.alignedAlloc(u8, alignment, contents.len + 1);
    errdefer allocator.free(buffer);
    std.mem.copyForwards(u8, buffer[0..contents.len], contents);
    buffer[buffer.len - 1] = 0;
    return buffer;
}

pub fn loadShader(
    self: *@This(),
    shaderName: []const u8,
    stage: gpu.GPUShaderStage,
    num_samplers: u32, // The number of samplers defined in the shader.
    num_storage_textures: u32, // The number of storage textures defined in the shader.
    num_storage_buffers: u32, // The number of storage buffers defined in the shader.
    num_uniform_buffers: u32, // The number of uniform buffers defined in the shader.
) !*gpu.GPUShader {
    const spath = try std.fmt.allocPrintSentinel(self.allocator, "{s}/{s}{s}", .{ self.shaderpath, shaderName, self.shadersuffix }, 0);
    defer self.allocator.free(spath);

    printIo(self.io_context, "loading shader {s}\n", .{spath});

    const fileContents = try loadFileAlloc(self.io_context, spath, .@"8", self.allocator);
    defer self.allocator.free(fileContents);
    const sci = gpu.GPUShaderCreateInfo{
        .code = @ptrCast(fileContents.ptr),
        .entrypoint = @ptrCast(self.entrypoint.ptr),
        .format = self.shaderformat,
        .code_size = fileContents.len - 1,
        .stage = stage,
        .num_samplers = num_samplers,
        .num_storage_textures = num_storage_textures, // The number of storage textures defined in the shader.
        .num_storage_buffers = num_storage_buffers, // The number of storage buffers defined in the shader.
        .num_uniform_buffers = num_uniform_buffers, // The number of uniform buffers defined in the shader.
        .props = 0,
    };

    return self.device.createGPUShader(&sci).?;
}

pub fn loop(self: *@This()) !void {
    printIo(self.io_context, "loop started\n", .{});
    try self.startContext();
    while (self.running) {
        const now = std.Io.Timestamp.now(self.io_context, .awake);
        const dt = secondsFromDuration(self.last_frame_time.durationTo(now));
        self.last_frame_time = now;
        self.update(dt);
    }
}

fn preferredGpuBackend() ?[*:0]const u8 {
    return switch (builtin.os.tag) {
        .windows => "vulkan",
        .macos => "metal",
        else => null,
    };
}

const builtin = @import("builtin");

fn update(self: *@This(), dt: f64) void {
    var event: sdl3.Event = undefined;
    while (events_api.pollEvent(&event)) {
        switch (event._type) {
            @intFromEnum(events_api.EventType.eventQuit) => {
                self.running = false;
            },
            @intFromEnum(events_api.EventType.eventKeyDown) => {
                if (event.key.scancode == .scancodeEscape) {
                    self.running = false;
                }
            },
            else => {},
        }
    }

    self.draw(dt);
    printIo(self.io_context, "frametime {d:.3}ms (fps: {d:.1})\r", .{ dt * 1000, 1 / dt });
}

pub fn draw(self: *@This(), dt: f64) void {
    self.totalTime += dt;

    const cmd = self.device.acquireGPUCommandBuffer().?;
    var swapchain_texture: ?*gpu.GPUTexture = null;
    {
        const buffer = self.device.mapGPUTransferBuffer(self.colorBufferTransfer, true).?;

        var b: [*][4]f32 = @ptrCast(@alignCast(buffer));

        b[0] = .{ @floatCast(std.math.sin(self.totalTime * 3 * 2 + 0.8) * 0.2 + 0.8), 0.4, 0.4, 1.0 };
        b[1] = .{ 0.4, @floatCast(std.math.sin(self.totalTime * 2 * 2 + 0.3) * 0.2 + 0.8), 0.4, 1.0 };
        b[2] = .{ 0.4, 0.4, @floatCast(std.math.sin(self.totalTime * 4 * 2) * 0.2 + 0.8), 1.0 };

        self.device.unmapGPUTransferBuffer(self.colorBufferTransfer);
    }

    {
        const copyPass = cmd.beginGPUCopyPass().?;
        defer copyPass.endGPUCopyPass();
        copyPass.uploadToGPUBuffer(&.{ .transfer_buffer = self.colorBufferTransfer, .offset = 0 }, &.{
            .buffer = self.colorBuffer,
            .offset = 0,
            .size = 4 * 12,
        }, true);
    }

    if (cmd.waitAndAcquireGPUSwapchainTexture(@ptrCast(self.window), &swapchain_texture, null, null)) {
        var targetInfo: gpu.GPUColorTargetInfo = std.mem.zeroes(gpu.GPUColorTargetInfo);
        targetInfo.texture = swapchain_texture.?;
        targetInfo.clear_color = .{ .r = 0.1, .g = 0.1, .b = 0.1, .a = 1.0 };
        targetInfo.load_op = .loadopClear;
        targetInfo.store_op = .storeopStore;

        const renderpass = cmd.beginGPURenderPass(&targetInfo, 1, null).?;
        var vertex_storage_buffers = [_]?*gpu.GPUBuffer{self.colorBuffer};
        renderpass.bindGPUGraphicsPipeline(self.pipeline);
        renderpass.bindGPUVertexStorageBuffers(0, &vertex_storage_buffers, 1);
        renderpass.setGPUScissor(&self.scissor);
        renderpass.drawGPUPrimitives(3, 1, 0, 0);
        renderpass.endGPURenderPass();
    }

    printIo(self.io_context, "rendering time: {d:.3}ms ", .{self.frameStamp()});

    _ = cmd.submitGPUCommandBuffer();
}

pub fn destroy(self: *@This()) void {
    self.device.releaseWindowFromGPUDevice(@ptrCast(self.window));
    self.window.destroyWindow();

    self.allocator.destroy(self);
}

pub fn main(init: std.process.Init) !void {
    printIo(init.io, "hello world... n", .{});
    const app = try create(init.gpa, init.io);
    try app.loop();
    defer app.destroy();
}

const hello_triangle_vert = @import("hello-triangle.vert");
const sdl3 = @import("sdl3");
const gpu = sdl3.gpu;
const events_api = sdl3.events_api;
const std = @import("std");
