const std = @import("std");
const rl = @import("raylib");
const rover_mod = @import("rover");
const Rover = rover_mod.Rover;
const constants = @import("constants");

pub fn main() void {
    rl.InitWindow(constants.window_width, constants.window_height, "Mysyq Game");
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

    while (!rl.WindowShouldClose()) {
        handleControls(&rover);

        {
            rl.BeginTextureMode(render_texture);
            defer rl.EndTextureMode();
            rl.ClearBackground(rl.RED);
            rl.DrawRectangle(rover.x * 8, rover.y * 8, 8, 8, rl.GREEN);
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
    }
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
