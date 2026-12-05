const std = @import("std");
const math = std.math;

pub const PI: f64 = math.pi;

pub const inner_radius: f64 = 1.0; // R1
pub const outer_radius: f64 = 2.0; // R2

pub const theta_step: f64 = 0.07;
pub const phi_step: f64 = 0.07;

pub const k1: f64 = 18.0;
pub const k2: f64 = 5.0;

pub const width: usize = 80;
pub const height: usize = 24;

pub const Math = struct {
    pub fn get_torus_point(theta: f64, phi: f64) @Vector(3, f64) {
        return .{
            (outer_radius + inner_radius * @cos(theta)) * @cos(phi),
            inner_radius * @sin(theta),
            -((outer_radius + inner_radius * @cos(theta))) * @sin(phi),
        };
    }

    pub fn rotate_around_x(point: @Vector(3, f64), angle: f64) @Vector(3, f64) {
        return .{ point[0], (point[1] * @cos(angle)) + (point[2] * @sin(angle)), -(point[1] * @sin(angle)) + (point[2] * @cos(angle)) };
    }

    pub fn rotate_around_y(point: @Vector(3, f64), angle: f64) @Vector(3, f64) {
        return .{ (point[0] * @cos(angle)) - (point[2] * @sin(angle)), point[1], (point[0] * @sin(angle)) + (point[2] * @cos(angle)) };
    }

    pub fn rotate_around_z(point: @Vector(3, f64), angle: f64) @Vector(3, f64) {
        return .{ (point[0] * @cos(angle)) + (point[1] * @sin(angle)), -(point[0] * @sin(angle)) + (point[1] * @cos(angle)), point[2] };
    }

    pub fn perspective_projection(point: @Vector(3, f64)) ?@Vector(2, f64) {
        const depth: f64 = k2 + point[2];

        if (depth <= 0.0) {
            return null;
        }

        return .{ k1 * (point[0] / depth), k1 * (point[1] / depth) };
    }

    pub fn calculate_normal(theta: f64, phi: f64) @Vector(3, f64) {
        return .{
            @cos(theta) * @cos(phi),
            @sin(theta),
            -@cos(theta) * @sin(phi),
        };
    }
};
