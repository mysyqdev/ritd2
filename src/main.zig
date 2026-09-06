const std = @import("std");
const rl = @import("raylib");
const Rover = @import("./Rover.zig").Rover;
const ritd = @import("./ritd.zig");
const Position = ritd.Position;

const Rock = struct {
    pos: Position,

    pub fn handleCollision(self: *Rock, rover: Rover) void {
        switch (rover.direction) {
            .up => self.pos.y -= 1,
            .left => self.pos.x -= 1,
            .down => self.pos.y += 1,
            .right => self.pos.x += 1,
        }
    }

    pub fn predictDisplacement(self: Rock, rover: Rover) Position {
        return Position{
            .x = switch (rover.direction) {
                .left => self.pos.x - 1,
                .right => self.pos.x + 1,
                else => self.pos.x,
            },
            .y = switch (rover.direction) {
                .up => self.pos.y - 1,
                .down => self.pos.y + 1,
                else => self.pos.y,
            },
        };
    }
};

const Battery = struct {
    pos: Position,

    pub fn handleCollision(rover: *Rover) void {
        rover.battery += 30;
    }
};

pub fn main() void {
    rl.InitWindow(ritd.window_width, ritd.window_height, "Rover In The Dark 2");
    defer rl.CloseWindow();
    rl.SetTargetFPS(60);

    const render_texture = rl.LoadRenderTexture(ritd.virtual_width, ritd.virtual_height);
    defer rl.UnloadRenderTexture(render_texture);
    rl.SetTextureFilter(render_texture.texture, rl.TEXTURE_FILTER_POINT);

    var rover = Rover{
        .pos = Position{ .x = 8, .y = 8 },
        .battery = 100,
        .direction = .up,
        .vision_map = @splat(@splat(false)),
    };

    var buffer: [ritd.max_tiles]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&buffer);
    const allocator = fba.allocator();

    var rocks = std.ArrayList(Rock).initCapacity(allocator, 2) catch unreachable;
    defer rocks.deinit(allocator);
    rocks.append(allocator, Rock{ .pos = Position{ .x = 4, .y = 4 } }) catch unreachable;
    rocks.append(allocator, Rock{ .pos = Position{ .x = 7, .y = 7 } }) catch unreachable;

    var batteries = std.MultiArrayList(Battery).initCapacity(allocator, 2) catch unreachable;
    defer batteries.deinit(allocator);
    batteries.appendAssumeCapacity(Battery{ .pos = Position{ .x = 2, .y = 2 } });
    batteries.appendAssumeCapacity(Battery{ .pos = Position{ .x = 8, .y = 2 } });

    while (!rl.WindowShouldClose()) {
        handleControls(&rover, rocks, &batteries);

        {
            rl.BeginTextureMode(render_texture);
            defer rl.EndTextureMode();
            rl.ClearBackground(rl.RED);
            rl.DrawRectangle(rover.pos.x * 8, rover.pos.y * 8, 8, 8, rl.GREEN);
            for (rocks.items) |rock| {
                rl.DrawRectangle(rock.pos.x * 8, rock.pos.y * 8, 8, 8, rl.BROWN);
            }
            for (batteries.items(.pos)) |pos| {
                rl.DrawRectangle(pos.x * 8, pos.y * 8, 8, 8, rl.DARKBLUE);
            }
            for (rover.vision_map, 0..) |column, x| {
                for (column, 0..) |cell, y| {
                    if (!cell) {
                        rl.DrawRectangle(@intCast(x * 8), @intCast(y * 8), 8, 8, rl.WHITE);
                    }
                }
            }
        }

        rl.BeginDrawing();
        defer rl.EndDrawing();
        rl.DrawTexturePro(
            render_texture.texture,
            rl.Rectangle{ .x = 0, .y = 0, .width = ritd.virtual_width, .height = -ritd.virtual_height },
            rl.Rectangle{ .x = 0, .y = 0, .width = ritd.window_width, .height = ritd.window_height },
            rl.Vector2{ .x = 0, .y = 0 },
            0,
            rl.WHITE,
        );
        rl.DrawText(rl.TextFormat("%i", rover.battery), 10, 10, 50, rl.BLACK);
    }
}

fn handleControls(
    rover: *Rover,
    rocks: std.ArrayList(Rock),
    batteries: *std.MultiArrayList(Battery),
) void {
    var didMove = false;

    if (rl.IsKeyPressed(rl.KEY_W)) {
        rover.move(.up);
        didMove = true;
    }
    if (rl.IsKeyPressed(rl.KEY_A)) {
        rover.move(.left);
        didMove = true;
    }
    if (rl.IsKeyPressed(rl.KEY_S)) {
        rover.move(.down);
        didMove = true;
    }
    if (rl.IsKeyPressed(rl.KEY_D)) {
        rover.move(.right);
        didMove = true;
    }

    if (didMove) {
        // NOTE: Find a way to optimize this
        for (0..rocks.capacity) |i| {
            if (ritd.checkCollision(rover.pos, rocks.items[i].pos)) {
                const nextPos = rocks.items[i].predictDisplacement(rover.*);
                var isMerging = false;
                for (0..rocks.capacity) |j| {
                    if (ritd.checkCollision(nextPos, rocks.items[j].pos)) {
                        isMerging = true;
                        break;
                    }
                }

                if (isMerging) {
                    switch (rover.direction) { // undo rover's move
                        .up => rover.pos.y += 1,
                        .left => rover.pos.x += 1,
                        .down => rover.pos.y -= 1,
                        .right => rover.pos.x -= 1,
                    }
                } else {
                    rocks.items[i].handleCollision(rover.*);
                }
                break;
            }
        }

        for (batteries.items(.pos), 0..batteries.len) |pos, i| {
            if (ritd.checkCollision(rover.pos, pos)) {
                Battery.handleCollision(rover);
                batteries.orderedRemove(i);
                break;
            }
        }
    }

    if (rl.IsKeyPressed(rl.KEY_SPACE)) {
        rover.scan();
    }
}
