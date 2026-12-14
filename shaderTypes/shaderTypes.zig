// Copyright (c) peterino2@github.com
//
// just struct definitions

const std = @import("std");

pub const vec2 = extern struct {
    x: f32,
    y: f32,

    pub fn from(o: anytype) @This() {
        return .{
            .x = o.x,
            .y = o.y,
        };
    }
};

pub const int = i32;
pub const uint = u32;

pub const u8vec4 = [4]u8;

pub const vec3 = extern struct {
    x: f32,
    y: f32,
    z: f32,

    pub fn from(o: anytype) @This() {
        return .{
            .x = o.x,
            .y = o.y,
            .z = o.z,
            .pad = 0,
        };
    }
};

pub const vec4 = extern struct {
    x: f32,
    y: f32,
    z: f32,
    w: f32,

    pub fn from(o: anytype) @This() {
        return .{
            .x = o.x,
            .y = o.y,
            .z = o.z,
            .w = o.w,
        };
    }
};

pub const mat4 = [4][4]f32;

pub const float = f32;

pub fn CheckFieldDetails(
    comptime T: type,
    comptime fieldName: []const u8,
    expectedOffset: usize,
    expectedSize: usize,
) void {
    const offset = @offsetOf(T, fieldName);
    const size = @sizeOf(@TypeOf(@field(std.mem.zeroes(T), fieldName)));
    if (offset != expectedOffset) {
        const msg = std.fmt.comptimePrint(
            "Unexpected field offset, {s} was expected at offset {d} but found at offset {d}",
            .{ fieldName, expectedOffset, offset },
        );
        @compileError(msg);
    }

    if (size != expectedSize) {
        const msg = std.fmt.comptimePrint(
            "Unexpected field size, '{s}' was expected with size {d} but found at size {d}",
            .{ fieldName, expectedSize, size },
        );
        @compileError(msg);
    }
}

pub fn ValidateGeneratedStruct(comptime T: type) void {
    for (@field(T, "FieldDetails")) |detail| {
        CheckFieldDetails(T, detail.name, detail.offset, detail.size);
    }
}

pub const FieldDetail = struct {
    name: []const u8,
    size: usize,
    offset: usize,
};

pub const ShaderLoadArgs = struct {
    num_samplers: u32 = 0, // The number of samplers defined in the shader.
    num_storage_textures: u32 = 0, // The number of storage textures defined in the shader.
    num_storage_buffers: u32 = 0, // The number of storage buffers defined in the shader.
    num_uniform_buffers: u32 = 0, // The number of uniform buffers defined in the shader.
};

pub const BufferInfo = union(enum(usize)) {
    sampler: u32, // sampler
    texture: u32, // storage texture
    storage: u32, // storate buffer object
    uniform: u32, // uniform/push constant
};
