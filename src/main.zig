const std = @import("std");
const Io = std.Io;
const c = @import("c");
const math = @import("math.zig");
const zcraft = @import("zcraft");

const SHADES = ".,-~:;=!*#$@";

fn rotatePoint(point: @Vector(3, f64), angle_a: f64, angle_b: f64) @Vector(3, f64) {
    const rotated_x = math.Math.rotate_around_x(point, angle_a);
    return math.Math.rotate_around_z(rotated_x, angle_b);
}

fn renderFrame(angle_a: f64, angle_b: f64) void {
    var frame: [math.height][math.width]u8 = undefined;
    var z_buffer: [math.height][math.width]f64 = undefined;

    for (0..math.height) |y| {
        @memset(frame[y][0..], ' ');

        for (0..math.width) |x| {
            z_buffer[y][x] = 1.0e30;
        }
    }

    const light: @Vector(3, f64) = .{ 0.0, 1.0 / @sqrt(2.0), -1.0 / @sqrt(2.0) };
    var theta: f64 = 0.0;

    while (theta < 2.0 * math.PI) : (theta += math.theta_step) {
        var phi: f64 = 0.0;

        while (phi < 2.0 * math.PI) : (phi += math.phi_step) {
            const point = math.Math.get_torus_point(theta, phi);
            const normal = math.Math.calculate_normal(theta, phi);

            // 3. Rotate both point and normal.
            const rotated_point = rotatePoint(point, angle_a, angle_b);
            const rotated_normal = rotatePoint(normal, angle_a, angle_b);

            const projected = math.Math.perspective_projection(rotated_point) orelse continue;
            const screen_x_f = @as(f64, @floatFromInt(math.width)) / 2.0 + projected[0];
            const screen_y_f = @as(f64, @floatFromInt(math.height)) / 2.0 - projected[1] * 0.5;

            if (screen_x_f < 0.0 or
                screen_x_f >= @as(f64, @floatFromInt(math.width)) or
                screen_y_f < 0.0 or
                screen_y_f >= @as(f64, @floatFromInt(math.height)))
            {
                continue;
            }

            const screen_x: usize = @intFromFloat(screen_x_f);
            const screen_y: usize = @intFromFloat(screen_y_f);

            const depth = math.k2 + rotated_point[2];

            if (depth >= z_buffer[screen_y][screen_x]) {
                continue;
            }

            const brightness = rotated_normal[0] * light[0] + rotated_normal[1] * light[1] + rotated_normal[2] * light[2];
            const intensity = @max(0.0, brightness);

            const shade_index: usize = @intFromFloat(
                intensity * @as(f64, @floatFromInt(SHADES.len - 1)),
            );

            z_buffer[screen_y][screen_x] = depth;
            frame[screen_y][screen_x] = SHADES[shade_index];
        }
    }

    _ = c.write(1, "\x1b[H", 3);

    for (0..math.height) |y| {
        _ = c.write(1, frame[y][0..].ptr, math.width);
        _ = c.write(1, "\n", 1);
    }
}

pub fn main() void {
    _ = c.write(1, "\x1b[2J\x1b[?25l", 11);

    var angle_a: f64 = 0.0;
    var angle_b: f64 = 0.0;

    while (true) {
        renderFrame(angle_a, angle_b);

        angle_a += 0.04;
        angle_b += 0.02;

        _ = c.usleep(33_000);
    }
}
