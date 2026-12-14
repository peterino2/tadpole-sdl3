const std = @import("std");
pub const c = @import("c.zig").c;
const properties_api = @import("properties.zig");

pub const PropertiesID = properties_api.PropertiesID;

pub const unsupported = struct {
    pub const SDL_IOprintf = "varargs function is not representable in Zig";
    pub const SDL_IOvprintf = "varargs function is not representable in Zig";
};

pub const IOStatus = enum(c_int) {
    ioStatusReady, //Everything is ready (no errors and not EOF).
    ioStatusError, //Read or write I/O error
    ioStatusEof, //End of file
    ioStatusNotReady, //Non blocking I/O, not ready
    ioStatusReadonly, //Tried to write a read-only buffer
    ioStatusWriteonly, //Tried to read a write-only buffer
};

pub const IOWhence = enum(c_int) {
    ioSeekSet, //Seek from the beginning of data
    ioSeekCur, //Seek relative to current read point
    ioSeekEnd, //Seek relative to the end of data
};

pub const IOStreamInterface = extern struct {
    version: u32,
    size: ?*const fn (?*anyopaque) callconv(.c) i64,
    seek: ?*const fn (?*anyopaque, i64, IOWhence) callconv(.c) i64,
    read: ?*const fn (?*anyopaque, ?*anyopaque, usize, ?*IOStatus) callconv(.c) usize,
    write: ?*const fn (?*anyopaque, ?*const anyopaque, usize, ?*IOStatus) callconv(.c) usize,
    flush: ?*const fn (?*anyopaque, ?*IOStatus) callconv(.c) bool,
    close: ?*const fn (?*anyopaque) callconv(.c) bool,
};

pub const IOStream = opaque {
    pub inline fn closeIO(iostream: *IOStream) bool {
        return @bitCast(c.SDL_CloseIO(@ptrCast(@alignCast(iostream))));
    }

    pub inline fn getIOProperties(iostream: *IOStream) PropertiesID {
        return c.SDL_GetIOProperties(@ptrCast(@alignCast(iostream)));
    }

    pub inline fn getIOStatus(iostream: *IOStream) IOStatus {
        return @fromBackingInt(@intCast(c.SDL_GetIOStatus(@ptrCast(@alignCast(iostream)))));
    }

    pub inline fn getIOSize(iostream: *IOStream) i64 {
        return c.SDL_GetIOSize(@ptrCast(@alignCast(iostream)));
    }

    pub inline fn seekIO(iostream: *IOStream, offset: i64, whence: IOWhence) i64 {
        return c.SDL_SeekIO(@ptrCast(@alignCast(iostream)), offset, @intCast(@backingInt(whence)));
    }

    pub inline fn tellIO(iostream: *IOStream) i64 {
        return c.SDL_TellIO(@ptrCast(@alignCast(iostream)));
    }

    pub inline fn readIO(iostream: *IOStream, ptr: ?*anyopaque, size: usize) usize {
        return c.SDL_ReadIO(@ptrCast(@alignCast(iostream)), ptr, size);
    }

    pub inline fn writeIO(iostream: *IOStream, ptr: ?*const anyopaque, size: usize) usize {
        return c.SDL_WriteIO(@ptrCast(@alignCast(iostream)), ptr, size);
    }

    pub inline fn flushIO(iostream: *IOStream) bool {
        return @bitCast(c.SDL_FlushIO(@ptrCast(@alignCast(iostream))));
    }

    pub inline fn loadFile_IO(iostream: *IOStream, datasize: ?*usize, closeio: bool) ?*anyopaque {
        return c.SDL_LoadFile_IO(@ptrCast(@alignCast(iostream)), datasize, @bitCast(closeio));
    }

    pub inline fn saveFile_IO(iostream: *IOStream, data: ?*const anyopaque, datasize: usize, closeio: bool) bool {
        return @bitCast(c.SDL_SaveFile_IO(@ptrCast(@alignCast(iostream)), data, datasize, @bitCast(closeio)));
    }

    pub inline fn readU8(iostream: *IOStream, value: [*c]u8) bool {
        return @bitCast(c.SDL_ReadU8(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readS8(iostream: *IOStream, value: ?*i8) bool {
        return @bitCast(c.SDL_ReadS8(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readU16LE(iostream: *IOStream, value: ?*u16) bool {
        return @bitCast(c.SDL_ReadU16LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readS16LE(iostream: *IOStream, value: ?*i16) bool {
        return @bitCast(c.SDL_ReadS16LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readU16BE(iostream: *IOStream, value: ?*u16) bool {
        return @bitCast(c.SDL_ReadU16BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readS16BE(iostream: *IOStream, value: ?*i16) bool {
        return @bitCast(c.SDL_ReadS16BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readU32LE(iostream: *IOStream, value: ?*u32) bool {
        return @bitCast(c.SDL_ReadU32LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readS32LE(iostream: *IOStream, value: ?*i32) bool {
        return @bitCast(c.SDL_ReadS32LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readU32BE(iostream: *IOStream, value: ?*u32) bool {
        return @bitCast(c.SDL_ReadU32BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readS32BE(iostream: *IOStream, value: ?*i32) bool {
        return @bitCast(c.SDL_ReadS32BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readU64LE(iostream: *IOStream, value: ?*u64) bool {
        return @bitCast(c.SDL_ReadU64LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readS64LE(iostream: *IOStream, value: ?*i64) bool {
        return @bitCast(c.SDL_ReadS64LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readU64BE(iostream: *IOStream, value: ?*u64) bool {
        return @bitCast(c.SDL_ReadU64BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn readS64BE(iostream: *IOStream, value: ?*i64) bool {
        return @bitCast(c.SDL_ReadS64BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeU8(iostream: *IOStream, value: u8) bool {
        return @bitCast(c.SDL_WriteU8(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeS8(iostream: *IOStream, value: i8) bool {
        return @bitCast(c.SDL_WriteS8(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeU16LE(iostream: *IOStream, value: u16) bool {
        return @bitCast(c.SDL_WriteU16LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeS16LE(iostream: *IOStream, value: i16) bool {
        return @bitCast(c.SDL_WriteS16LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeU16BE(iostream: *IOStream, value: u16) bool {
        return @bitCast(c.SDL_WriteU16BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeS16BE(iostream: *IOStream, value: i16) bool {
        return @bitCast(c.SDL_WriteS16BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeU32LE(iostream: *IOStream, value: u32) bool {
        return @bitCast(c.SDL_WriteU32LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeS32LE(iostream: *IOStream, value: i32) bool {
        return @bitCast(c.SDL_WriteS32LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeU32BE(iostream: *IOStream, value: u32) bool {
        return @bitCast(c.SDL_WriteU32BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeS32BE(iostream: *IOStream, value: i32) bool {
        return @bitCast(c.SDL_WriteS32BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeU64LE(iostream: *IOStream, value: u64) bool {
        return @bitCast(c.SDL_WriteU64LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeS64LE(iostream: *IOStream, value: i64) bool {
        return @bitCast(c.SDL_WriteS64LE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeU64BE(iostream: *IOStream, value: u64) bool {
        return @bitCast(c.SDL_WriteU64BE(@ptrCast(@alignCast(iostream)), value));
    }

    pub inline fn writeS64BE(iostream: *IOStream, value: i64) bool {
        return @bitCast(c.SDL_WriteS64BE(@ptrCast(@alignCast(iostream)), value));
    }
};

pub inline fn ioFromFile(file: [*c]const u8, mode: [*c]const u8) ?*IOStream {
    return @ptrCast(@alignCast(c.SDL_IOFromFile(file, mode)));
}

pub inline fn ioFromMem(mem: ?*anyopaque, size: usize) ?*IOStream {
    return @ptrCast(@alignCast(c.SDL_IOFromMem(mem, size)));
}

pub inline fn ioFromConstMem(mem: ?*const anyopaque, size: usize) ?*IOStream {
    return @ptrCast(@alignCast(c.SDL_IOFromConstMem(mem, size)));
}

pub inline fn ioFromDynamicMem() ?*IOStream {
    return @ptrCast(@alignCast(c.SDL_IOFromDynamicMem()));
}

pub inline fn openIO(iface: ?*const IOStreamInterface, userdata: ?*anyopaque) ?*IOStream {
    return @ptrCast(@alignCast(c.SDL_OpenIO(@ptrCast(@alignCast(iface)), userdata)));
}

pub inline fn loadFile(file: [*c]const u8, datasize: ?*usize) ?*anyopaque {
    return c.SDL_LoadFile(file, datasize);
}

pub inline fn saveFile(file: [*c]const u8, data: ?*const anyopaque, datasize: usize) bool {
    return @bitCast(c.SDL_SaveFile(file, data, datasize));
}
