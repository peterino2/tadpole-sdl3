const std = @import("std");
pub const c = @import("c.zig").c;
pub const GUID = extern struct {
    data: [16]u8,
};

pub inline fn guidToString(guid: GUID, pszGUID: [*c]u8, cbGUID: c_int) void {
    return c.SDL_GUIDToString(@as(*const c.SDL_GUID, @ptrCast(@alignCast(&guid))).*, pszGUID, cbGUID);
}

pub inline fn stringToGUID(pchGUID: [*c]const u8) GUID {
    return @as(*const GUID, @ptrCast(@alignCast(&c.SDL_StringToGUID(pchGUID)))).*;
}
