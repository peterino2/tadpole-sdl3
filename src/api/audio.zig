const std = @import("std");
pub const c = @import("c.zig").c;
const iostream_api = @import("iostream.zig");
const properties_api = @import("properties.zig");

pub const IOStream = iostream_api.IOStream;
pub const PropertiesID = properties_api.PropertiesID;

pub const AudioFormat = enum(c_int) {
    audioUnknown = 0x0000, //Unspecified audio format
    audioU8 = 0x0008, //Unsigned 8-bit samples
    audioS8 = 0x8008, //Signed 8-bit samples
    audioS16le = 0x8010, //Signed 16-bit samples
    audioS16be = 0x9010, //As above, but big-endian byte order
    audioS32le = 0x8020, //32-bit integer samples
    audioS32be = 0x9020, //As above, but big-endian byte order
    audioF32le = 0x8120, //32-bit floating point samples
    audioF32be = 0x9120, //As above, but big-endian byte order

    pub const audioS16 = .audioS16le;
    pub const audioS32 = .audioS32le;
    pub const audioF32 = .audioF32le;
};

pub const AudioDeviceID = u32;

pub const AudioSpec = extern struct {
    format: AudioFormat, // Audio data format
    channels: c_int, // Number of channels: 1 mono, 2 stereo, etc
    freq: c_int, // sample rate: sample frames per second
};

pub const AudioStream = opaque {
    pub inline fn unbindAudioStream(audiostream: *AudioStream) void {
        return c.SDL_UnbindAudioStream(@ptrCast(@alignCast(audiostream)));
    }

    pub inline fn getAudioStreamDevice(audiostream: *AudioStream) AudioDeviceID {
        return c.SDL_GetAudioStreamDevice(@ptrCast(@alignCast(audiostream)));
    }

    pub inline fn getAudioStreamProperties(audiostream: *AudioStream) PropertiesID {
        return c.SDL_GetAudioStreamProperties(@ptrCast(@alignCast(audiostream)));
    }

    pub inline fn getAudioStreamFormat(audiostream: *AudioStream, src_spec: ?*AudioSpec, dst_spec: ?*AudioSpec) bool {
        return @bitCast(c.SDL_GetAudioStreamFormat(@ptrCast(@alignCast(audiostream)), @ptrCast(@alignCast(src_spec)), @ptrCast(@alignCast(dst_spec))));
    }

    pub inline fn setAudioStreamFormat(audiostream: *AudioStream, src_spec: ?*const AudioSpec, dst_spec: ?*const AudioSpec) bool {
        return @bitCast(c.SDL_SetAudioStreamFormat(@ptrCast(@alignCast(audiostream)), @ptrCast(@alignCast(src_spec)), @ptrCast(@alignCast(dst_spec))));
    }

    pub inline fn getAudioStreamFrequencyRatio(audiostream: *AudioStream) f32 {
        return c.SDL_GetAudioStreamFrequencyRatio(@ptrCast(@alignCast(audiostream)));
    }

    pub inline fn setAudioStreamFrequencyRatio(audiostream: *AudioStream, ratio: f32) bool {
        return @bitCast(c.SDL_SetAudioStreamFrequencyRatio(@ptrCast(@alignCast(audiostream)), ratio));
    }

    pub inline fn getAudioStreamGain(audiostream: *AudioStream) f32 {
        return c.SDL_GetAudioStreamGain(@ptrCast(@alignCast(audiostream)));
    }

    pub inline fn setAudioStreamGain(audiostream: *AudioStream, gain: f32) bool {
        return @bitCast(c.SDL_SetAudioStreamGain(@ptrCast(@alignCast(audiostream)), gain));
    }

    pub inline fn getAudioStreamInputChannelMap(audiostream: *AudioStream, count: ?*c_int) *c_int {
        return c.SDL_GetAudioStreamInputChannelMap(@ptrCast(@alignCast(audiostream)), count);
    }

    pub inline fn getAudioStreamOutputChannelMap(audiostream: *AudioStream, count: ?*c_int) *c_int {
        return c.SDL_GetAudioStreamOutputChannelMap(@ptrCast(@alignCast(audiostream)), count);
    }

    pub inline fn setAudioStreamInputChannelMap(audiostream: *AudioStream, chmap: [*c]const c_int, count: c_int) bool {
        return @bitCast(c.SDL_SetAudioStreamInputChannelMap(@ptrCast(@alignCast(audiostream)), chmap, count));
    }

    pub inline fn setAudioStreamOutputChannelMap(audiostream: *AudioStream, chmap: [*c]const c_int, count: c_int) bool {
        return @bitCast(c.SDL_SetAudioStreamOutputChannelMap(@ptrCast(@alignCast(audiostream)), chmap, count));
    }

    pub inline fn putAudioStreamData(audiostream: *AudioStream, buf: ?*const anyopaque, len: c_int) bool {
        return @bitCast(c.SDL_PutAudioStreamData(@ptrCast(@alignCast(audiostream)), buf, len));
    }

    pub inline fn putAudioStreamDataNoCopy(audiostream: *AudioStream, buf: ?*const anyopaque, len: c_int, callback: AudioStreamDataCompleteCallback, userdata: ?*anyopaque) bool {
        return @bitCast(c.SDL_PutAudioStreamDataNoCopy(@ptrCast(@alignCast(audiostream)), buf, len, callback, userdata));
    }

    pub inline fn putAudioStreamPlanarData(audiostream: *AudioStream, channel_buffers: [*c]const *anyopaque, num_channels: c_int, num_samples: c_int) bool {
        return @bitCast(c.SDL_PutAudioStreamPlanarData(@ptrCast(@alignCast(audiostream)), channel_buffers, num_channels, num_samples));
    }

    pub inline fn getAudioStreamData(audiostream: *AudioStream, buf: ?*anyopaque, len: c_int) c_int {
        return c.SDL_GetAudioStreamData(@ptrCast(@alignCast(audiostream)), buf, len);
    }

    pub inline fn getAudioStreamAvailable(audiostream: *AudioStream) c_int {
        return c.SDL_GetAudioStreamAvailable(@ptrCast(@alignCast(audiostream)));
    }

    pub inline fn getAudioStreamQueued(audiostream: *AudioStream) c_int {
        return c.SDL_GetAudioStreamQueued(@ptrCast(@alignCast(audiostream)));
    }

    pub inline fn flushAudioStream(audiostream: *AudioStream) bool {
        return @bitCast(c.SDL_FlushAudioStream(@ptrCast(@alignCast(audiostream))));
    }

    pub inline fn clearAudioStream(audiostream: *AudioStream) bool {
        return @bitCast(c.SDL_ClearAudioStream(@ptrCast(@alignCast(audiostream))));
    }

    pub inline fn pauseAudioStreamDevice(audiostream: *AudioStream) bool {
        return @bitCast(c.SDL_PauseAudioStreamDevice(@ptrCast(@alignCast(audiostream))));
    }

    pub inline fn resumeAudioStreamDevice(audiostream: *AudioStream) bool {
        return @bitCast(c.SDL_ResumeAudioStreamDevice(@ptrCast(@alignCast(audiostream))));
    }

    pub inline fn audioStreamDevicePaused(audiostream: *AudioStream) bool {
        return @bitCast(c.SDL_AudioStreamDevicePaused(@ptrCast(@alignCast(audiostream))));
    }

    pub inline fn lockAudioStream(audiostream: *AudioStream) bool {
        return @bitCast(c.SDL_LockAudioStream(@ptrCast(@alignCast(audiostream))));
    }

    pub inline fn unlockAudioStream(audiostream: *AudioStream) bool {
        return @bitCast(c.SDL_UnlockAudioStream(@ptrCast(@alignCast(audiostream))));
    }

    pub inline fn setAudioStreamGetCallback(audiostream: *AudioStream, callback: AudioStreamCallback, userdata: ?*anyopaque) bool {
        return @bitCast(c.SDL_SetAudioStreamGetCallback(@ptrCast(@alignCast(audiostream)), callback, userdata));
    }

    pub inline fn setAudioStreamPutCallback(audiostream: *AudioStream, callback: AudioStreamCallback, userdata: ?*anyopaque) bool {
        return @bitCast(c.SDL_SetAudioStreamPutCallback(@ptrCast(@alignCast(audiostream)), callback, userdata));
    }

    pub inline fn destroyAudioStream(audiostream: *AudioStream) void {
        return c.SDL_DestroyAudioStream(@ptrCast(@alignCast(audiostream)));
    }
};

pub inline fn getNumAudioDrivers() c_int {
    return c.SDL_GetNumAudioDrivers();
}

pub inline fn getAudioDriver(index: c_int) [*c]const u8 {
    return c.SDL_GetAudioDriver(index);
}

pub inline fn getCurrentAudioDriver() [*c]const u8 {
    return c.SDL_GetCurrentAudioDriver();
}

pub inline fn getAudioPlaybackDevices(count: ?*c_int) ?*AudioDeviceID {
    return c.SDL_GetAudioPlaybackDevices(count);
}

pub inline fn getAudioRecordingDevices(count: ?*c_int) ?*AudioDeviceID {
    return c.SDL_GetAudioRecordingDevices(count);
}

pub inline fn getAudioDeviceName(devid: AudioDeviceID) [*c]const u8 {
    return c.SDL_GetAudioDeviceName(devid);
}

pub inline fn getAudioDeviceFormat(devid: AudioDeviceID, spec: ?*AudioSpec, sample_frames: ?*c_int) bool {
    return @bitCast(c.SDL_GetAudioDeviceFormat(devid, @ptrCast(@alignCast(spec)), sample_frames));
}

pub inline fn getAudioDeviceChannelMap(devid: AudioDeviceID, count: ?*c_int) *c_int {
    return c.SDL_GetAudioDeviceChannelMap(devid, count);
}

pub inline fn openAudioDevice(devid: AudioDeviceID, spec: ?*const AudioSpec) AudioDeviceID {
    return c.SDL_OpenAudioDevice(devid, @ptrCast(@alignCast(spec)));
}

pub inline fn isAudioDevicePhysical(devid: AudioDeviceID) bool {
    return @bitCast(c.SDL_IsAudioDevicePhysical(devid));
}

pub inline fn isAudioDevicePlayback(devid: AudioDeviceID) bool {
    return @bitCast(c.SDL_IsAudioDevicePlayback(devid));
}

pub inline fn pauseAudioDevice(devid: AudioDeviceID) bool {
    return @bitCast(c.SDL_PauseAudioDevice(devid));
}

pub inline fn resumeAudioDevice(devid: AudioDeviceID) bool {
    return @bitCast(c.SDL_ResumeAudioDevice(devid));
}

pub inline fn audioDevicePaused(devid: AudioDeviceID) bool {
    return @bitCast(c.SDL_AudioDevicePaused(devid));
}

pub inline fn getAudioDeviceGain(devid: AudioDeviceID) f32 {
    return c.SDL_GetAudioDeviceGain(devid);
}

pub inline fn setAudioDeviceGain(devid: AudioDeviceID, gain: f32) bool {
    return @bitCast(c.SDL_SetAudioDeviceGain(devid, gain));
}

pub inline fn closeAudioDevice(devid: AudioDeviceID) void {
    return c.SDL_CloseAudioDevice(devid);
}

pub inline fn bindAudioStreams(devid: AudioDeviceID, streams: [*c]const ?*AudioStream, num_streams: c_int) bool {
    return @bitCast(c.SDL_BindAudioStreams(devid, @ptrCast(@alignCast(streams)), num_streams));
}

pub inline fn bindAudioStream(devid: AudioDeviceID, stream: ?*AudioStream) bool {
    return @bitCast(c.SDL_BindAudioStream(devid, @ptrCast(@alignCast(stream))));
}

pub inline fn unbindAudioStreams(streams: [*c]const ?*AudioStream, num_streams: c_int) void {
    return c.SDL_UnbindAudioStreams(@ptrCast(@alignCast(streams)), num_streams);
}

pub inline fn createAudioStream(src_spec: ?*const AudioSpec, dst_spec: ?*const AudioSpec) ?*AudioStream {
    return @ptrCast(@alignCast(c.SDL_CreateAudioStream(@ptrCast(@alignCast(src_spec)), @ptrCast(@alignCast(dst_spec)))));
}

pub const AudioStreamDataCompleteCallback = c.SDL_AudioStreamDataCompleteCallback;

pub const AudioStreamCallback = c.SDL_AudioStreamCallback;

pub inline fn openAudioDeviceStream(devid: AudioDeviceID, spec: ?*const AudioSpec, callback: AudioStreamCallback, userdata: ?*anyopaque) ?*AudioStream {
    return @ptrCast(@alignCast(c.SDL_OpenAudioDeviceStream(devid, @ptrCast(@alignCast(spec)), callback, userdata)));
}

pub const AudioPostmixCallback = c.SDL_AudioPostmixCallback;

pub inline fn setAudioPostmixCallback(devid: AudioDeviceID, callback: AudioPostmixCallback, userdata: ?*anyopaque) bool {
    return @bitCast(c.SDL_SetAudioPostmixCallback(devid, callback, userdata));
}

pub inline fn loadWAV_IO(src: ?*IOStream, closeio: bool, spec: ?*AudioSpec, audio_buf: [*c][*c]u8, audio_len: ?*u32) bool {
    return @bitCast(c.SDL_LoadWAV_IO(@ptrCast(@alignCast(src)), @bitCast(closeio), @ptrCast(@alignCast(spec)), audio_buf, audio_len));
}

pub inline fn loadWAV(path: [*c]const u8, spec: ?*AudioSpec, audio_buf: [*c][*c]u8, audio_len: ?*u32) bool {
    return @bitCast(c.SDL_LoadWAV(path, @ptrCast(@alignCast(spec)), audio_buf, audio_len));
}

pub inline fn mixAudio(dst: [*c]u8, src: [*c]const u8, format: AudioFormat, len: u32, volume: f32) bool {
    return @bitCast(c.SDL_MixAudio(dst, src, @intCast(@backingInt(format)), len, volume));
}

pub inline fn convertAudioSamples(src_spec: ?*const AudioSpec, src_data: [*c]const u8, src_len: c_int, dst_spec: ?*const AudioSpec, dst_data: [*c][*c]u8, dst_len: ?*c_int) bool {
    return @bitCast(c.SDL_ConvertAudioSamples(@ptrCast(@alignCast(src_spec)), src_data, src_len, @ptrCast(@alignCast(dst_spec)), dst_data, dst_len));
}

pub inline fn getAudioFormatName(format: AudioFormat) [*c]const u8 {
    return c.SDL_GetAudioFormatName(@intCast(@backingInt(format)));
}

pub inline fn getSilenceValueForFormat(format: AudioFormat) c_int {
    return c.SDL_GetSilenceValueForFormat(@intCast(@backingInt(format)));
}
