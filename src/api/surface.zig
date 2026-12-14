const std = @import("std");
pub const c = @import("c.zig").c;
const pixels_api = @import("pixels.zig");
const blendmode_api = @import("blendmode.zig");
const iostream_api = @import("iostream.zig");
const rect_api = @import("rect.zig");
const properties_api = @import("properties.zig");

pub const PixelFormat = pixels_api.PixelFormat;
pub const BlendMode = blendmode_api.BlendMode;
pub const IOStream = iostream_api.IOStream;
pub const Rect = rect_api.Rect;
pub const Palette = pixels_api.Palette;
pub const Color = pixels_api.Color;
pub const Colorspace = pixels_api.Colorspace;
pub const PropertiesID = properties_api.PropertiesID;

pub const SurfaceFlags = packed struct(u32) {
    surfacePreallocated: bool = false, // Surface uses preallocated pixel memory
    surfaceLockNeeded: bool = false, // Surface needs to be locked to access pixels
    surfaceLocked: bool = false, // Surface is currently locked
    surfaceSimdAligned: bool = false, // Surface uses pixel memory allocated with SDL_aligned_alloc()
    pad0: u27 = 0,
    rsvd: bool = false,

    pub const None = SurfaceFlags{};
};

pub const ScaleMode = enum(c_int) {
    scalemodeInvalid = -1,
    scalemodeNearest, //nearest pixel sampling
    scalemodeLinear, //linear filtering
    scalemodePixelart, //nearest pixel sampling with improved scaling for pixel art, available since SDL 3.4.0
};

pub const FlipMode = packed struct(u32) {
    flipHorizontal: bool = false, // flip horizontally
    flipVertical: bool = false, // flip vertically
    pad0: u29 = 0,
    rsvd: bool = false,

    pub const None = FlipMode{};
};

pub const Surface = opaque {
    pub inline fn destroySurface(surface: *Surface) void {
        return c.SDL_DestroySurface(@ptrCast(@alignCast(surface)));
    }

    pub inline fn getSurfaceProperties(surface: *Surface) PropertiesID {
        return c.SDL_GetSurfaceProperties(@ptrCast(@alignCast(surface)));
    }

    pub inline fn setSurfaceColorspace(surface: *Surface, colorspace: Colorspace) bool {
        return @bitCast(c.SDL_SetSurfaceColorspace(@ptrCast(@alignCast(surface)), @intCast(@backingInt(colorspace))));
    }

    pub inline fn getSurfaceColorspace(surface: *Surface) Colorspace {
        return @fromBackingInt(@intCast(c.SDL_GetSurfaceColorspace(@ptrCast(@alignCast(surface)))));
    }

    pub inline fn createSurfacePalette(surface: *Surface) ?*Palette {
        return @ptrCast(@alignCast(c.SDL_CreateSurfacePalette(@ptrCast(@alignCast(surface)))));
    }

    pub inline fn setSurfacePalette(surface: *Surface, palette: ?*Palette) bool {
        return @bitCast(c.SDL_SetSurfacePalette(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(palette))));
    }

    pub inline fn getSurfacePalette(surface: *Surface) ?*Palette {
        return @ptrCast(@alignCast(c.SDL_GetSurfacePalette(@ptrCast(@alignCast(surface)))));
    }

    pub inline fn addSurfaceAlternateImage(surface: *Surface, image: ?*Surface) bool {
        return @bitCast(c.SDL_AddSurfaceAlternateImage(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(image))));
    }

    pub inline fn surfaceHasAlternateImages(surface: *Surface) bool {
        return @bitCast(c.SDL_SurfaceHasAlternateImages(@ptrCast(@alignCast(surface))));
    }

    pub inline fn getSurfaceImages(surface: *Surface, count: ?*c_int) [*c]?*Surface {
        return @ptrCast(@alignCast(c.SDL_GetSurfaceImages(@ptrCast(@alignCast(surface)), count)));
    }

    pub inline fn removeSurfaceAlternateImages(surface: *Surface) void {
        return c.SDL_RemoveSurfaceAlternateImages(@ptrCast(@alignCast(surface)));
    }

    pub inline fn lockSurface(surface: *Surface) bool {
        return @bitCast(c.SDL_LockSurface(@ptrCast(@alignCast(surface))));
    }

    pub inline fn unlockSurface(surface: *Surface) void {
        return c.SDL_UnlockSurface(@ptrCast(@alignCast(surface)));
    }

    pub inline fn saveBMP_IO(surface: *Surface, dst: ?*IOStream, closeio: bool) bool {
        return @bitCast(c.SDL_SaveBMP_IO(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(dst)), @bitCast(closeio)));
    }

    pub inline fn saveBMP(surface: *Surface, file: [*c]const u8) bool {
        return @bitCast(c.SDL_SaveBMP(@ptrCast(@alignCast(surface)), file));
    }

    pub inline fn savePNG_IO(surface: *Surface, dst: ?*IOStream, closeio: bool) bool {
        return @bitCast(c.SDL_SavePNG_IO(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(dst)), @bitCast(closeio)));
    }

    pub inline fn savePNG(surface: *Surface, file: [*c]const u8) bool {
        return @bitCast(c.SDL_SavePNG(@ptrCast(@alignCast(surface)), file));
    }

    pub inline fn setSurfaceRLE(surface: *Surface, enabled: bool) bool {
        return @bitCast(c.SDL_SetSurfaceRLE(@ptrCast(@alignCast(surface)), @bitCast(enabled)));
    }

    pub inline fn surfaceHasRLE(surface: *Surface) bool {
        return @bitCast(c.SDL_SurfaceHasRLE(@ptrCast(@alignCast(surface))));
    }

    pub inline fn setSurfaceColorKey(surface: *Surface, enabled: bool, key: u32) bool {
        return @bitCast(c.SDL_SetSurfaceColorKey(@ptrCast(@alignCast(surface)), @bitCast(enabled), key));
    }

    pub inline fn surfaceHasColorKey(surface: *Surface) bool {
        return @bitCast(c.SDL_SurfaceHasColorKey(@ptrCast(@alignCast(surface))));
    }

    pub inline fn getSurfaceColorKey(surface: *Surface, key: ?*u32) bool {
        return @bitCast(c.SDL_GetSurfaceColorKey(@ptrCast(@alignCast(surface)), key));
    }

    pub inline fn setSurfaceColorMod(surface: *Surface, r: u8, g: u8, b: u8) bool {
        return @bitCast(c.SDL_SetSurfaceColorMod(@ptrCast(@alignCast(surface)), r, g, b));
    }

    pub inline fn getSurfaceColorMod(surface: *Surface, r: [*c]u8, g: [*c]u8, b: [*c]u8) bool {
        return @bitCast(c.SDL_GetSurfaceColorMod(@ptrCast(@alignCast(surface)), r, g, b));
    }

    pub inline fn setSurfaceAlphaMod(surface: *Surface, alpha: u8) bool {
        return @bitCast(c.SDL_SetSurfaceAlphaMod(@ptrCast(@alignCast(surface)), alpha));
    }

    pub inline fn getSurfaceAlphaMod(surface: *Surface, alpha: [*c]u8) bool {
        return @bitCast(c.SDL_GetSurfaceAlphaMod(@ptrCast(@alignCast(surface)), alpha));
    }

    pub inline fn setSurfaceBlendMode(surface: *Surface, blendMode: BlendMode) bool {
        return @bitCast(c.SDL_SetSurfaceBlendMode(@ptrCast(@alignCast(surface)), blendMode));
    }

    pub inline fn getSurfaceBlendMode(surface: *Surface, blendMode: ?*BlendMode) bool {
        return @bitCast(c.SDL_GetSurfaceBlendMode(@ptrCast(@alignCast(surface)), blendMode));
    }

    pub inline fn setSurfaceClipRect(surface: *Surface, rect: ?*const Rect) bool {
        return @bitCast(c.SDL_SetSurfaceClipRect(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(rect))));
    }

    pub inline fn getSurfaceClipRect(surface: *Surface, rect: ?*Rect) bool {
        return @bitCast(c.SDL_GetSurfaceClipRect(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(rect))));
    }

    pub inline fn flipSurface(surface: *Surface, flip: FlipMode) bool {
        return @bitCast(c.SDL_FlipSurface(@ptrCast(@alignCast(surface)), @bitCast(flip)));
    }

    pub inline fn rotateSurface(surface: *Surface, angle: f32) ?*Surface {
        return @ptrCast(@alignCast(c.SDL_RotateSurface(@ptrCast(@alignCast(surface)), angle)));
    }

    pub inline fn duplicateSurface(surface: *Surface) ?*Surface {
        return @ptrCast(@alignCast(c.SDL_DuplicateSurface(@ptrCast(@alignCast(surface)))));
    }

    pub inline fn scaleSurface(surface: *Surface, width: c_int, height: c_int, scaleMode: ScaleMode) ?*Surface {
        return @ptrCast(@alignCast(c.SDL_ScaleSurface(@ptrCast(@alignCast(surface)), width, height, @intCast(@backingInt(scaleMode)))));
    }

    pub inline fn convertSurface(surface: *Surface, format: PixelFormat) ?*Surface {
        return @ptrCast(@alignCast(c.SDL_ConvertSurface(@ptrCast(@alignCast(surface)), @intCast(@backingInt(format)))));
    }

    pub inline fn convertSurfaceAndColorspace(surface: *Surface, format: PixelFormat, palette: ?*Palette, colorspace: Colorspace, props: PropertiesID) ?*Surface {
        return @ptrCast(@alignCast(c.SDL_ConvertSurfaceAndColorspace(@ptrCast(@alignCast(surface)), @intCast(@backingInt(format)), @ptrCast(@alignCast(palette)), @intCast(@backingInt(colorspace)), props)));
    }

    pub inline fn premultiplySurfaceAlpha(surface: *Surface, linear: bool) bool {
        return @bitCast(c.SDL_PremultiplySurfaceAlpha(@ptrCast(@alignCast(surface)), @bitCast(linear)));
    }

    pub inline fn clearSurface(surface: *Surface, r: f32, g: f32, b: f32, a: f32) bool {
        return @bitCast(c.SDL_ClearSurface(@ptrCast(@alignCast(surface)), r, g, b, a));
    }

    pub inline fn fillSurfaceRect(surface: *Surface, rect: ?*const Rect, color: u32) bool {
        return @bitCast(c.SDL_FillSurfaceRect(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(rect)), color));
    }

    pub inline fn fillSurfaceRects(surface: *Surface, rects: ?*const Rect, count: c_int, color: u32) bool {
        return @bitCast(c.SDL_FillSurfaceRects(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(rects)), count, color));
    }

    pub inline fn blitSurface(surface: *Surface, srcrect: ?*const Rect, dst: ?*Surface, dstrect: ?*const Rect) bool {
        return @bitCast(c.SDL_BlitSurface(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(srcrect)), @ptrCast(@alignCast(dst)), @ptrCast(@alignCast(dstrect))));
    }

    pub inline fn blitSurfaceUnchecked(surface: *Surface, srcrect: ?*const Rect, dst: ?*Surface, dstrect: ?*const Rect) bool {
        return @bitCast(c.SDL_BlitSurfaceUnchecked(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(srcrect)), @ptrCast(@alignCast(dst)), @ptrCast(@alignCast(dstrect))));
    }

    pub inline fn blitSurfaceScaled(surface: *Surface, srcrect: ?*const Rect, dst: ?*Surface, dstrect: ?*const Rect, scaleMode: ScaleMode) bool {
        return @bitCast(c.SDL_BlitSurfaceScaled(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(srcrect)), @ptrCast(@alignCast(dst)), @ptrCast(@alignCast(dstrect)), @intCast(@backingInt(scaleMode))));
    }

    pub inline fn blitSurfaceUncheckedScaled(surface: *Surface, srcrect: ?*const Rect, dst: ?*Surface, dstrect: ?*const Rect, scaleMode: ScaleMode) bool {
        return @bitCast(c.SDL_BlitSurfaceUncheckedScaled(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(srcrect)), @ptrCast(@alignCast(dst)), @ptrCast(@alignCast(dstrect)), @intCast(@backingInt(scaleMode))));
    }

    pub inline fn stretchSurface(surface: *Surface, srcrect: ?*const Rect, dst: ?*Surface, dstrect: ?*const Rect, scaleMode: ScaleMode) bool {
        return @bitCast(c.SDL_StretchSurface(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(srcrect)), @ptrCast(@alignCast(dst)), @ptrCast(@alignCast(dstrect)), @intCast(@backingInt(scaleMode))));
    }

    pub inline fn blitSurfaceTiled(surface: *Surface, srcrect: ?*const Rect, dst: ?*Surface, dstrect: ?*const Rect) bool {
        return @bitCast(c.SDL_BlitSurfaceTiled(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(srcrect)), @ptrCast(@alignCast(dst)), @ptrCast(@alignCast(dstrect))));
    }

    pub inline fn blitSurfaceTiledWithScale(surface: *Surface, srcrect: ?*const Rect, scale: f32, scaleMode: ScaleMode, dst: ?*Surface, dstrect: ?*const Rect) bool {
        return @bitCast(c.SDL_BlitSurfaceTiledWithScale(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(srcrect)), scale, @intCast(@backingInt(scaleMode)), @ptrCast(@alignCast(dst)), @ptrCast(@alignCast(dstrect))));
    }

    pub inline fn blitSurface9Grid(surface: *Surface, srcrect: ?*const Rect, left_width: c_int, right_width: c_int, top_height: c_int, bottom_height: c_int, scale: f32, scaleMode: ScaleMode, dst: ?*Surface, dstrect: ?*const Rect) bool {
        return @bitCast(c.SDL_BlitSurface9Grid(@ptrCast(@alignCast(surface)), @ptrCast(@alignCast(srcrect)), left_width, right_width, top_height, bottom_height, scale, @intCast(@backingInt(scaleMode)), @ptrCast(@alignCast(dst)), @ptrCast(@alignCast(dstrect))));
    }

    pub inline fn mapSurfaceRGB(surface: *Surface, r: u8, g: u8, b: u8) u32 {
        return c.SDL_MapSurfaceRGB(@ptrCast(@alignCast(surface)), r, g, b);
    }

    pub inline fn mapSurfaceRGBA(surface: *Surface, r: u8, g: u8, b: u8, a: u8) u32 {
        return c.SDL_MapSurfaceRGBA(@ptrCast(@alignCast(surface)), r, g, b, a);
    }

    pub inline fn readSurfacePixel(surface: *Surface, x: c_int, y: c_int, r: [*c]u8, g: [*c]u8, b: [*c]u8, a: [*c]u8) bool {
        return @bitCast(c.SDL_ReadSurfacePixel(@ptrCast(@alignCast(surface)), x, y, r, g, b, a));
    }

    pub inline fn readSurfacePixelFloat(surface: *Surface, x: c_int, y: c_int, r: ?*f32, g: ?*f32, b: ?*f32, a: ?*f32) bool {
        return @bitCast(c.SDL_ReadSurfacePixelFloat(@ptrCast(@alignCast(surface)), x, y, r, g, b, a));
    }

    pub inline fn writeSurfacePixel(surface: *Surface, x: c_int, y: c_int, r: u8, g: u8, b: u8, a: u8) bool {
        return @bitCast(c.SDL_WriteSurfacePixel(@ptrCast(@alignCast(surface)), x, y, r, g, b, a));
    }

    pub inline fn writeSurfacePixelFloat(surface: *Surface, x: c_int, y: c_int, r: f32, g: f32, b: f32, a: f32) bool {
        return @bitCast(c.SDL_WriteSurfacePixelFloat(@ptrCast(@alignCast(surface)), x, y, r, g, b, a));
    }
};

pub inline fn createSurface(width: c_int, height: c_int, format: PixelFormat) ?*Surface {
    return @ptrCast(@alignCast(c.SDL_CreateSurface(width, height, @intCast(@backingInt(format)))));
}

pub inline fn createSurfaceFrom(width: c_int, height: c_int, format: PixelFormat, pixels: ?*anyopaque, pitch: c_int) ?*Surface {
    return @ptrCast(@alignCast(c.SDL_CreateSurfaceFrom(width, height, @intCast(@backingInt(format)), pixels, pitch)));
}

pub inline fn loadSurface_IO(src: ?*IOStream, closeio: bool) ?*Surface {
    return @ptrCast(@alignCast(c.SDL_LoadSurface_IO(@ptrCast(@alignCast(src)), @bitCast(closeio))));
}

pub inline fn loadSurface(file: [*c]const u8) ?*Surface {
    return @ptrCast(@alignCast(c.SDL_LoadSurface(file)));
}

pub inline fn loadBMP_IO(src: ?*IOStream, closeio: bool) ?*Surface {
    return @ptrCast(@alignCast(c.SDL_LoadBMP_IO(@ptrCast(@alignCast(src)), @bitCast(closeio))));
}

pub inline fn loadBMP(file: [*c]const u8) ?*Surface {
    return @ptrCast(@alignCast(c.SDL_LoadBMP(file)));
}

pub inline fn loadPNG_IO(src: ?*IOStream, closeio: bool) ?*Surface {
    return @ptrCast(@alignCast(c.SDL_LoadPNG_IO(@ptrCast(@alignCast(src)), @bitCast(closeio))));
}

pub inline fn loadPNG(file: [*c]const u8) ?*Surface {
    return @ptrCast(@alignCast(c.SDL_LoadPNG(file)));
}

pub inline fn convertPixels(width: c_int, height: c_int, src_format: PixelFormat, src: ?*const anyopaque, src_pitch: c_int, dst_format: PixelFormat, dst: ?*anyopaque, dst_pitch: c_int) bool {
    return @bitCast(c.SDL_ConvertPixels(width, height, @intCast(@backingInt(src_format)), src, src_pitch, @intCast(@backingInt(dst_format)), dst, dst_pitch));
}

pub inline fn convertPixelsAndColorspace(width: c_int, height: c_int, src_format: PixelFormat, src_colorspace: Colorspace, src_properties: PropertiesID, src: ?*const anyopaque, src_pitch: c_int, dst_format: PixelFormat, dst_colorspace: Colorspace, dst_properties: PropertiesID, dst: ?*anyopaque, dst_pitch: c_int) bool {
    return @bitCast(c.SDL_ConvertPixelsAndColorspace(width, height, @intCast(@backingInt(src_format)), @intCast(@backingInt(src_colorspace)), src_properties, src, src_pitch, @intCast(@backingInt(dst_format)), @intCast(@backingInt(dst_colorspace)), dst_properties, dst, dst_pitch));
}

pub inline fn premultiplyAlpha(width: c_int, height: c_int, src_format: PixelFormat, src: ?*const anyopaque, src_pitch: c_int, dst_format: PixelFormat, dst: ?*anyopaque, dst_pitch: c_int, linear: bool) bool {
    return @bitCast(c.SDL_PremultiplyAlpha(width, height, @intCast(@backingInt(src_format)), src, src_pitch, @intCast(@backingInt(dst_format)), dst, dst_pitch, @bitCast(linear)));
}
