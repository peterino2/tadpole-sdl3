allocator: std.mem.Allocator,
io_context: std.Io,

start_time: std.Io.Timestamp,
last_frame_time: std.Io.Timestamp,
// fillPipeline: *sdl3.GpuGraphicsPipeline = undefined,
// linePipeline: *sdl3.GpuGraphicsPipeline = undefined,
// viewport: sdl3.GpuViewport = undefined,
running: bool = true,
window: *sdl3.Window = undefined,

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

    self.window = sdl3.video.createWindow("hello-world", 640, 480, .{}).?;
}

pub fn loadFileAlloc(io_context: std.Io, filename: []const u8, comptime alignment: ?std.mem.Alignment, allocator: std.mem.Allocator) ![]u8 {
    const contents = try std.Io.Dir.cwd().readFileAlloc(io_context, filename, allocator, .limited(128 * 1024 * 1024));
    defer allocator.free(contents);

    const buffer: []u8 = try allocator.alignedAlloc(u8, alignment, contents.len + 1);
    errdefer allocator.free(buffer);
    std.mem.copyForwards(u8, buffer[0..contents.len], contents);
    buffer[buffer.len - 1] = 0;
    return buffer;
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
}

pub fn destroy(self: *@This()) void {
    self.window.destroyWindow();

    self.allocator.destroy(self);
}

pub fn main(init: std.process.Init) !void {
    std.debug.print("lmao?\n", .{});
    printIo(init.io, "hello world... n", .{});
    const app = try create(init.gpa, init.io);
    try app.loop();
    defer app.destroy();
}

const sdl3 = @import("sdl3");
const events_api = sdl3.events_api;
const std = @import("std");
