const std = @import("std");
const rl = @import("raylib");

const virtual_width = 128;
const virtual_height = 128;
const window_scale = 6;
const window_width = virtual_width * window_scale;
const window_height = virtual_height * window_scale;

const Rover = struct {
    x: u8,
    y: u8,
    direction: Direction,
};

const Direction = enum {
    up,
    left,
    down,
    right,
};

pub fn main() void {
    rl.InitWindow(window_width, window_height, "Mysyq Game");
    defer rl.CloseWindow();

    const render_texture = rl.LoadRenderTexture(virtual_width, virtual_height);
    defer rl.UnloadRenderTexture(render_texture);
    rl.SetTextureFilter(render_texture.texture, rl.TEXTURE_FILTER_POINT);

    var rover = Rover{
        .x = 8,
        .y = 8,
        .direction = .up,
    };

    while (!rl.WindowShouldClose()) {
        handleControls(&rover);

        {
            rl.BeginTextureMode(render_texture);
            defer rl.EndTextureMode();
            rl.ClearBackground(rl.GREEN);
            rl.DrawRectangle(rover.x * 8, rover.y * 8, 8, 8, rl.WHITE);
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

fn moveRover(rover: *Rover, direction: Direction) void {
    rover.*.direction = direction;
    switch (rover.*.direction) {
        .up => if (rover.*.y > 0) {
            rover.*.y -= 1;
        },
        .left => if (rover.*.x > 0) {
            rover.*.x -= 1;
        },
        .down => if (rover.*.y < 15) {
            rover.*.y += 1;
        },
        .right => if (rover.*.x < 15) {
            rover.*.x += 1;
        },
    }
}

fn handleControls(rover: *Rover) void {
    if (rl.IsKeyPressed(rl.KEY_W)) {
        moveRover(rover, .up);
    }
    if (rl.IsKeyPressed(rl.KEY_A)) {
        moveRover(rover, .left);
    }
    if (rl.IsKeyPressed(rl.KEY_S)) {
        moveRover(rover, .down);
    }
    if (rl.IsKeyPressed(rl.KEY_D)) {
        moveRover(rover, .right);
    }
}
