const std = @import("std");
pub const c = @import("c.zig").c;
const stdinc_api = @import("stdinc.zig");

pub const FunctionPointer = stdinc_api.FunctionPointer;

pub const SharedObject = opaque {
    pub inline fn loadFunction(sharedobject: *SharedObject, name: [*c]const u8) FunctionPointer {
        return c.SDL_LoadFunction(@ptrCast(@alignCast(sharedobject)), name);
    }

    pub inline fn unloadObject(sharedobject: *SharedObject) void {
        return c.SDL_UnloadObject(@ptrCast(@alignCast(sharedobject)));
    }
};

pub inline fn loadObject(sofile: [*c]const u8) ?*SharedObject {
    return @ptrCast(@alignCast(c.SDL_LoadObject(sofile)));
}
