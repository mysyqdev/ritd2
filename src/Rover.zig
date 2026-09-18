const std = @import("std");
const ritd = @import("./ritd.zig");
const Rock = @import("./Rock.zig").Rock;
const Position = ritd.Position;
const Direction = ritd.Direction;

const VisionMap = [ritd.tiles_amount][ritd.tiles_amount]bool; // true == visible

pub const Rover = struct {
    pos: ritd.Position,
    battery: i8,
    direction: Direction,
    vision_map: VisionMap,

    pub fn move(self: *Rover, direction: Direction) void {
        self.battery -= 1;
        self.direction = direction;
        // Probably remove position restrictions
        // so that rover could change levels
        // and place rocks as walls
        switch (self.direction) {
            .up => if (self.pos.y > 0) {
                self.pos.y -= 1;
            },
            .left => if (self.pos.x > 0) {
                self.pos.x -= 1;
            },
            .down => if (self.pos.y < 15) {
                self.pos.y += 1;
            },
            .right => if (self.pos.x < 15) {
                self.pos.x += 1;
            },
        }
    }

    pub fn undoMove(self: *Rover) void {
        switch (self.direction) {
            .up => self.pos.y += 1,
            .left => self.pos.x += 1,
            .down => self.pos.y -= 1,
            .right => self.pos.x -= 1,
        }
    }

    pub fn scan(self: *Rover, rocks: std.ArrayList(Rock)) void {
        const x = self.pos.x;
        const y = self.pos.y;
        self.battery -= 20;
        self.vision_map = @splat(@splat(false)); // reset the map

        const scanSize = 4;
        var vertexes: [ritd.tiles_amount]?Position = @splat(null);

        // Reverse draw triangle with collision detection
        switch (self.direction) {
            .up => {
                const x1 = bounded(x - scanSize);
                const x2 = bounded(x + scanSize);
                for (0..@intCast(x2 - x1 + 1)) |i| {
                    vertexes[i] = ritd.Position{ .x = x1 + @as(i8, @intCast(i)), .y = bounded(y - scanSize) };
                }
            },
            .left => {
                const y1 = bounded(y + scanSize);
                const y2 = bounded(y - scanSize);
                for (0..@intCast(y1 - y2 + 1)) |i| {
                    vertexes[i] = ritd.Position{ .x = x - scanSize, .y = y1 - @as(i8, @intCast(i)) };
                }
            },
            .down => {
                const x1 = bounded(x + scanSize);
                const x2 = bounded(x - scanSize);
                for (0..@intCast(x1 - x2 + 1)) |i| {
                    vertexes[i] = ritd.Position{ .x = x1 - @as(i8, @intCast(i)), .y = bounded(y + scanSize) };
                }
            },
            .right => {
                const y1 = bounded(y - scanSize);
                const y2 = bounded(y + scanSize);
                for (0..@intCast(y2 - y1 + 1)) |i| {
                    vertexes[i] = ritd.Position{ .x = x + scanSize, .y = y1 + @as(i8, @intCast(i)) };
                }
            },
        }

        for (vertexes) |opt_vertex| {
            if (opt_vertex) |vertex| {
                plotLine(&self.vision_map, self.pos, vertex, rocks);
            } else break;
        }
    }
};

fn bounded(c: i8) i8 {
    return std.math.clamp(c, 0, ritd.tiles_amount);
}

fn plotLine(map: *VisionMap, a: Position, b: Position, rocks: std.ArrayList(Rock)) void {
    var x0 = a.x;
    const x1 = b.x;
    var y0 = a.y;
    const y1 = b.y;

    const dx = @abs(x1 - x0);
    const sx: i8 = if (x0 < x1) 1 else -1;
    const dy = -@as(i16, @abs(y1 - y0));
    const sy: i8 = if (y0 < y1) 1 else -1;

    var err = dx + dy;

    outer: while (true) {
        map[@intCast(x0)][@intCast(y0)] = true;
        // check for rock
        for (rocks.items) |rock| {
            if (rock.pos.x == x0 and rock.pos.y == y0) break :outer;
        }

        const e2 = 2 * err;
        if (e2 >= dy) {
            if (x0 == x1) break;
            err += dy;
            x0 += sx;
        }

        if (e2 <= dx) {
            if (y0 == y1) break;
            err += dx;
            y0 += sy;
        }
    }
}
