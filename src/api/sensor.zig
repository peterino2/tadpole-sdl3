const std = @import("std");
pub const c = @import("c.zig").c;
const properties_api = @import("properties.zig");

pub const PropertiesID = properties_api.PropertiesID;

pub const Sensor = opaque {
    pub inline fn getSensorProperties(sensor: *Sensor) PropertiesID {
        return c.SDL_GetSensorProperties(@ptrCast(@alignCast(sensor)));
    }

    pub inline fn getSensorName(sensor: *Sensor) [*c]const u8 {
        return c.SDL_GetSensorName(@ptrCast(@alignCast(sensor)));
    }

    pub inline fn getSensorType(sensor: *Sensor) SensorType {
        return @fromBackingInt(@intCast(c.SDL_GetSensorType(@ptrCast(@alignCast(sensor)))));
    }

    pub inline fn getSensorNonPortableType(sensor: *Sensor) c_int {
        return c.SDL_GetSensorNonPortableType(@ptrCast(@alignCast(sensor)));
    }

    pub inline fn getSensorID(sensor: *Sensor) SensorID {
        return c.SDL_GetSensorID(@ptrCast(@alignCast(sensor)));
    }

    pub inline fn getSensorData(sensor: *Sensor, data: ?*f32, num_values: c_int) bool {
        return @bitCast(c.SDL_GetSensorData(@ptrCast(@alignCast(sensor)), data, num_values));
    }

    pub inline fn closeSensor(sensor: *Sensor) void {
        return c.SDL_CloseSensor(@ptrCast(@alignCast(sensor)));
    }
};

pub const SensorID = u32;

pub const SensorType = enum(c_int) {
    sensorInvalid = -1, //Returned for an invalid sensor
    sensorUnknown, //Unknown sensor type
    sensorAccel, //Accelerometer
    sensorGyro, //Gyroscope
    sensorAccelL, //Accelerometer for left Joy-Con controller and Wii nunchuk
    sensorGyroL, //Gyroscope for left Joy-Con controller
    sensorAccelR, //Accelerometer for right Joy-Con controller
    sensorGyroR, //Gyroscope for right Joy-Con controller
    sensorCount,
};

pub inline fn getSensors(count: ?*c_int) ?*SensorID {
    return c.SDL_GetSensors(count);
}

pub inline fn getSensorNameForID(instance_id: SensorID) [*c]const u8 {
    return c.SDL_GetSensorNameForID(instance_id);
}

pub inline fn getSensorTypeForID(instance_id: SensorID) SensorType {
    return @fromBackingInt(@intCast(c.SDL_GetSensorTypeForID(instance_id)));
}

pub inline fn getSensorNonPortableTypeForID(instance_id: SensorID) c_int {
    return c.SDL_GetSensorNonPortableTypeForID(instance_id);
}

pub inline fn openSensor(instance_id: SensorID) ?*Sensor {
    return @ptrCast(@alignCast(c.SDL_OpenSensor(instance_id)));
}

pub inline fn getSensorFromID(instance_id: SensorID) ?*Sensor {
    return @ptrCast(@alignCast(c.SDL_GetSensorFromID(instance_id)));
}

pub inline fn updateSensors() void {
    return c.SDL_UpdateSensors();
}
