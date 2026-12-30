pub const c = @import("c.zig").c;
pub const events_api = @import("api/events.zig");
pub const error_api = @import("api/error.zig");
pub const gamepad = @import("api/gamepad.zig");
pub const init_api = @import("api/init.zig");
pub const joystick = @import("api/joystick.zig");
pub const keyboard = @import("api/keyboard.zig");
pub const mouse = @import("api/mouse.zig");
pub const pen = @import("api/pen.zig");
pub const scancode_api = @import("api/scancode.zig");
pub const sensor = @import("api/sensor.zig");
pub const timer = @import("api/timer.zig");
pub const touch = @import("api/touch.zig");
pub const video = @import("api/video.zig");

pub const InitOptions = packed struct(c_int) {
    pad0: u4 = 0, // 0 - 3
    audio: bool = false, // 4
    video: bool = false, // 5
    pad1: u2 = 0, // 6-7
    pad2: u1 = 0, // 8
    joystick: bool = false, // 9
    pad3: u2 = 0, // 10-11
    haptic: bool = false, // 12
    gamepad: bool = false,
    events: bool = false,
    sensor: bool = false,
    camera: bool = false,
    pad4: u3 = 0,
    pad5: u12 = 0,
};

pub const AppResult = enum {
    app_continue,
    app_success,
    app_failure,
};

pub const Window = video.Window;
pub const Event = events_api.Event;
pub const EventType = events_api.EventType;
pub const Rect = video.Rect;

pub fn init(options: InitOptions) !void {
    if (!c.SDL_Init(@bitCast(options))) {
        return error.InitFailed;
    }
}

pub const EventWrapped = struct {
    event: Event,

    pub fn getEvent(self: @This()) EventType {
        return @bitCast(self.event._type);
    }
};

var gLastEvent: EventWrapped = undefined;
pub fn pollEvent() ?*EventWrapped {
    if (events_api.pollEvent(&gLastEvent.event)) {
        return &gLastEvent;
    }
    return null;
}

pub fn getMouseState(x: *f32, y: *f32) void {
    _ = c.SDL_GetMouseState(@ptrCast(x), @ptrCast(y));
}

pub fn getError() [*c]const u8 {
    return c.SDL_GetError();
}

pub fn hideCursor() void {
    _ = c.SDL_HideCursor();
}

pub fn showCursor() void {
    _ = c.SDL_ShowCursor();
}

pub const SDLVTable = @import("SDLVTable.zig");

const std = @import("std");
pub const gpu = @import("api/gpu.zig");
pub const Scancode = @import("scancode.zig").Scancode;
pub const shaderTypes = @import("shaderTypes");
