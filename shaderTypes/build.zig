const std = @import("std");

pub const Options = struct {
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
    monolithic: bool,
    tracy: bool,
    renderer: []const u8,
    box3d_validate: ?bool = null,
};

// standard set of options that all RibTech modules and dependenices shall use.
pub fn declareOptions(b: *std.Build) Options {
    return .{
        .target = b.standardTargetOptions(.{}),
        .optimize = b.standardOptimizeOption(.{}),
        .monolithic = b.option(bool, "monolithic", "builds RibTech dependencies for static linking") orelse false,
        .tracy = b.option(bool, "tracy", "builds with tracy support") orelse false,
        .renderer = b.option([]const u8, "renderer", "renderer backend: sgpu_main, gl_low_spec, headless") orelse "sgpu_main",
        .box3d_validate = b.option(bool, "box3d-validate", "enable heavy Box3D validation"),
    };
}

pub fn build(b: *std.Build) void {
    const opts = declareOptions(b);

    const mod = b.addModule("shaderTypes", .{
        .target = opts.target,
        .optimize = opts.optimize,
        .root_source_file = b.path("shaderTypes.zig"),
    });

    _ = mod;
}
