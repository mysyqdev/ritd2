const std = @import("std");
const rl = @import("raylib");
const builtin = @import("builtin");
const ritd = @import("./ritd.zig");
const Rover = @import("./Rover.zig").Rover;
const Rock = @import("./Rock.zig").Rock;
const Position = ritd.Position;

const Battery = struct {
    pos: Position,
};

const Object = enum {
    rock,
    battery,
};

var current_obj: Object = .rock;
var show_clouds = true;

var render_texture: rl.RenderTexture2D = undefined;
var player = Rover{
    .pos = Position{ .x = 8, .y = 8 },
    .battery = 100,
    .direction = .up,
    .vision_map = @splat(@splat(false)),
};
var buffer: [ritd.max_tiles]u8 = undefined;
var fba = std.heap.FixedBufferAllocator.init(&buffer);
const allocator = fba.allocator();

var rcks: std.ArrayList(Rock) = undefined;

var btteries: std.ArrayList(Battery) = undefined;

pub fn main() anyerror!void {
    rl.InitWindow(ritd.window_width, ritd.window_height, "Rover In The Dark 2");
    defer rl.CloseWindow();
    render_texture = rl.LoadRenderTexture(ritd.virtual_width, ritd.virtual_height);
    defer rl.UnloadRenderTexture(render_texture);

    rl.SetTextureFilter(render_texture.texture, rl.TEXTURE_FILTER_POINT);

    rcks = std.ArrayList(Rock).initCapacity(allocator, 10) catch unreachable;
    rcks.appendAssumeCapacity(Rock{ .pos = Position{ .x = 4, .y = 4 } });
    rcks.appendAssumeCapacity(Rock{ .pos = Position{ .x = 7, .y = 7 } });
    defer rcks.deinit(allocator);

    btteries = std.ArrayList(Battery).initCapacity(allocator, 5) catch unreachable;
    btteries.appendAssumeCapacity(Battery{ .pos = Position{ .x = 2, .y = 2 } });
    btteries.appendAssumeCapacity(Battery{ .pos = Position{ .x = 8, .y = 2 } });
    defer btteries.deinit(allocator);

    if (builtin.os.tag == .emscripten) {
        std.os.emscripten.emscripten_set_main_loop(@ptrCast(&updateDrawFrame), 0, 1);
    } else {
        rl.SetTargetFPS(60);

        while (!rl.WindowShouldClose()) {
            updateDrawFrame();
        }
    }
}

fn updateDrawFrame() callconv(.c) void {
    handleControls(&player, &rcks, &btteries);

    {
        rl.BeginTextureMode(render_texture);
        defer rl.EndTextureMode();
        rl.ClearBackground(rl.RED);
        rl.DrawRectangle(player.pos.x * 8, player.pos.y * 8, 8, 8, rl.GREEN);
        for (rcks.items) |rock| {
            rl.DrawRectangle(rock.pos.x * 8, rock.pos.y * 8, 8, 8, rl.BROWN);
        }
        for (btteries.items) |battery| {
            rl.DrawRectangle(battery.pos.x * 8, battery.pos.y * 8, 8, 8, rl.DARKBLUE);
        }
        if (show_clouds) {
            for (player.vision_map, 0..) |column, x| {
                for (column, 0..) |cell, y| {
                    if (!cell) {
                        rl.DrawRectangle(@intCast(x * 8), @intCast(y * 8), 8, 8, rl.BLACK);
                    }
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
    rl.DrawText(rl.TextFormat("%i", player.battery), 10, 10, 50, rl.DARKBLUE);
}

fn handleControls(
    rover: *Rover,
    rocks: *std.ArrayList(Rock),
    batteries: *std.ArrayList(Battery),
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
        for (0..rocks.items.len) |i| {
            if (ritd.checkCollision(rover.pos, rocks.items[i].pos)) {
                const nextPos = rocks.items[i].predictDisplacement(rover.direction);
                var isMerging = false;
                for (rocks.items) |rock| {
                    if (ritd.checkCollision(nextPos, rock.pos)) {
                        isMerging = true;
                        break;
                    }
                }
                for (batteries.items) |battery| {
                    if (ritd.checkCollision(nextPos, battery.pos)) {
                        isMerging = true;
                        break;
                    }
                }

                if (isMerging) {
                    rover.undoMove();
                } else {
                    rocks.items[i].handleCollision(rover.direction);
                }

                break;
            }
        }

        // Better not check for batteries if there was a collision with a rock
        for (batteries.items, 0..batteries.items.len) |battery, i| {
            if (ritd.checkCollision(rover.pos, battery.pos)) {
                rover.battery += 30;
                _ = batteries.orderedRemove(i);
                break;
            }
        }
    }

    if (rl.IsKeyPressed(rl.KEY_SPACE)) {
        rover.scan(rocks.*);
    }

    if (rl.IsMouseButtonPressed(rl.MOUSE_LEFT_BUTTON)) {
        const mouse_pos = rl.GetMousePosition();
        const obj_pos = ritd.Position{
            .x = @intFromFloat(mouse_pos.x / ritd.window_scale / ritd.tile_size),
            .y = @intFromFloat(mouse_pos.y / ritd.window_scale / ritd.tile_size),
        };

        switch (current_obj) {
            .rock => rocks.appendAssumeCapacity(Rock{ .pos = obj_pos }),
            .battery => batteries.appendAssumeCapacity(Battery{ .pos = obj_pos }),
        }
    }

    if (rl.IsKeyPressed(rl.KEY_M)) {
        show_clouds = !show_clouds;
    }
}
