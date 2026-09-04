const std = @import("std");
const rl = @import("raylib");
const Rover = @import("./Rover.zig").Rover;
const constants = @import("./constants.zig");

const Rock = struct {
    x: i8,
    y: i8,
};

const Position = struct {
    x: i8,
    y: i8,
};

const Battery = struct {
    pos: Position,
};

pub fn main() void {
    rl.InitWindow(constants.window_width, constants.window_height, "Rover In The Dark 2");
    defer rl.CloseWindow();

    const render_texture = rl.LoadRenderTexture(constants.virtual_width, constants.virtual_height);
    defer rl.UnloadRenderTexture(render_texture);
    rl.SetTextureFilter(render_texture.texture, rl.TEXTURE_FILTER_POINT);

    var rover = Rover{
        .x = 8,
        .y = 8,
        .battery = 100,
        .direction = .up,
        .vision_map = @splat(@splat(false)),
    };

    var buffer: [constants.tiles_amount * constants.tiles_amount]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&buffer);
    const allocator = fba.allocator();

    var rocks = std.ArrayList(Rock).initCapacity(allocator, 2) catch unreachable;
    defer rocks.deinit(allocator);
    rocks.append(allocator, Rock{
        .x = 4,
        .y = 4,
    }) catch unreachable;
    rocks.append(allocator, Rock{
        .x = 7,
        .y = 7,
    }) catch unreachable;

    var batteries = std.ArrayList(Battery).initCapacity(allocator, 2) catch unreachable;
    defer batteries.deinit(allocator);
    // batteries.appendAssumeCapacity(Battery{ .x = 2, .y = 2 });
    // batteries.appendAssumeCapacity(Battery{ .x = 8, .y = 2 });

    var multi_batteries = std.MultiArrayList(Battery).initCapacity(allocator, 2) catch unreachable;
    defer multi_batteries.deinit(allocator);
    multi_batteries.appendAssumeCapacity(Battery{ .pos = Position{ .x = 2, .y = 2 } });
    multi_batteries.appendAssumeCapacity(Battery{ .pos = Position{ .x = 8, .y = 2 } });

    while (!rl.WindowShouldClose()) {
        handleControls(&rover);
        for (0..rocks.capacity) |i| {
            checkCollision(&rover, &rocks.items[i]);
        }

        for (multi_batteries.items(.pos), 0..multi_batteries.len) |pos, i| {
            if (checkCollisionPos(&rover, pos)) {
                multi_batteries.orderedRemove(i);
            }
        }

        {
            rl.BeginTextureMode(render_texture);
            defer rl.EndTextureMode();
            rl.ClearBackground(rl.RED);
            rl.DrawRectangle(rover.x * 8, rover.y * 8, 8, 8, rl.GREEN);
            for (rocks.items) |rock| {
                rl.DrawRectangle(rock.x * 8, rock.y * 8, 8, 8, rl.BROWN);
            }
            // for (batteries.items) |battery| {
            //     rl.DrawRectangle(battery.pos.x * 8, battery.pos.y * 8, 8, 8, rl.DARKBLUE);
            // }
            for (multi_batteries.items(.pos)) |pos| {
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
            rl.Rectangle{ .x = 0, .y = 0, .width = constants.virtual_width, .height = -constants.virtual_height },
            rl.Rectangle{ .x = 0, .y = 0, .width = constants.window_width, .height = constants.window_height },
            rl.Vector2{ .x = 0, .y = 0 },
            0,
            rl.WHITE,
        );
        rl.DrawText(rl.TextFormat("%i", rover.battery), 10, 10, 50, rl.BLACK);
    }
}

fn checkCollision(rover: *Rover, rock: *Rock) void {
    if (rover.x == rock.x and rover.y == rock.y) {
        switch (rover.direction) {
            .up => rock.y -= 1,
            .left => rock.x -= 1,
            .down => rock.y += 1,
            .right => rock.x += 1,
        }
    }
}

fn checkCollisionPos(rover: *Rover, position: Position) bool {
    if (rover.x == position.x and rover.y == position.y) {
        std.debug.print("Battery collision\n", .{});
        rover.battery += 20;
        return true;
    }
    return false;
}

fn handleControls(rover: *Rover) void {
    if (rl.IsKeyPressed(rl.KEY_W)) {
        rover.move(.up);
    }
    if (rl.IsKeyPressed(rl.KEY_A)) {
        rover.move(.left);
    }
    if (rl.IsKeyPressed(rl.KEY_S)) {
        rover.move(.down);
    }
    if (rl.IsKeyPressed(rl.KEY_D)) {
        rover.move(.right);
    }

    if (rl.IsKeyPressed(rl.KEY_SPACE)) {
        rover.scan();
    }
}
