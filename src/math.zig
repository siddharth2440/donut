const std = @import("std");
const math = std.math;

pub const PI: f64 = math.pi;

pub const inner_radius: f64 = 1.0; // R1
pub const outer_radius: f64 = 2.0; // R2

const theta_step: f64 = 0.07;
const phi_step: f64 = 0.07;

const k1: f64 = 18.0;
const k2: f64 = 5.0;

const Math = struct {
    pub fn get_torus_point(r1: f64, r2: f64, theta: f64) @Vector(3, f64) {
        return .{ r2 + r1 * @cos(theta), r1 * @sin(theta), 0.0 };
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

        return .{ k1 * (point[0] / depth), k2 * (point[1] / depth) };
    }
};

// pub fn clear_screen(x_cells: f64, y_cells: f64) !void {}
