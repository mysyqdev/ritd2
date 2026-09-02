const std = @import("std");
const rl = @import("raylib");

const virtual_width = 128;
const virtual_height = 128;
const window_scale = 6;
const window_width = virtual_width * window_scale;
const window_height = virtual_height * window_scale;

pub fn main() void {
    rl.InitWindow(window_width, window_height, "Mysyq Game");
    defer rl.CloseWindow();

    const render_texture = rl.LoadRenderTexture(virtual_width, virtual_height);
    defer rl.UnloadRenderTexture(render_texture);
    rl.SetTextureFilter(render_texture.texture, rl.TEXTURE_FILTER_POINT);

    while (!rl.WindowShouldClose()) {
        {
            rl.BeginTextureMode(render_texture);
            defer rl.EndTextureMode();
            rl.ClearBackground(rl.GREEN);
        }

        rl.BeginDrawing();
        defer rl.EndDrawing();
        rl.DrawTexturePro(
            render_texture.texture,
            rl.Rectangle{ .x = 0, .y = 0, .width = virtual_width, .height = -virtual_height },
            rl.Rectangle{ .x = 0, .y = 0, .width = window_width, .height = window_height },
            rl.Vector2{ .x = 0, .y = 0 },
            0,
            rl.WHITE,
        );
    }
}
