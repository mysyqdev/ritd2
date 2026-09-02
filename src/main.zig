const std = @import("std");
const rl = @import("raylib");

const virtual_width = 128;
const virtual_height = 128;
const window_scale = 6;
const window_width = virtual_width * window_scale;
const window_height = virtual_height * window_scale;
const tile_size = 8;
const tiles_amount = virtual_width / tile_size;

const VisionMap = [tiles_amount][tiles_amount]bool; // true == visible

const Direction = enum {
    up,
    left,
    down,
    right,
};

const Rover = struct {
    x: u8,
    y: u8,
    battery: i8,
    direction: Direction,
    vision_map: VisionMap,

    fn move(self: *Rover, direction: Direction) void {
        self.direction = direction;
        switch (self.direction) {
            .up => if (self.y > 0) {
                self.y -= 1;
            },
            .left => if (self.x > 0) {
                self.x -= 1;
            },
            .down => if (self.y < 15) {
                self.y += 1;
            },
            .right => if (self.x < 15) {
                self.x += 1;
            },
        }
    }

    fn scan(self: *Rover) void {
        self.vision_map = @splat(@splat(false)); // reset the map
        self.vision_map[self.x][self.y] = true; // make origin of scan visible

        // How can optimize this?
        for (self.vision_map, 0..) |column, x| {
            for (column, 0..) |_, y| {
                switch (self.direction) {
                    .up => {
                        if (y < self.y) {
                            const diff = self.y - y;

                            if (x >= self.x -| diff and x <= self.x + diff) {
                                self.vision_map[x][y] = true;
                            }
                        }
                    },
                    .left => {
                        if (x < self.x) {
                            const diff = self.x - x;

                            if (y >= self.y -| diff and y <= self.y + diff) {
                                self.vision_map[x][y] = true;
                            }
                        }
                    },
                    .down => {
                        if (y > self.y) {
                            const diff = y - self.y;

                            if (x >= self.x -| diff and x <= self.x + diff) {
                                self.vision_map[x][y] = true;
                            }
                        }
                    },
                    .right => {
                        if (x > self.x) {
                            const diff = x - self.x;

                            if (y >= self.y -| diff and y <= self.y + diff) {
                                self.vision_map[x][y] = true;
                            }
                        }
                    },
                }
            }
        }
    }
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
            rl.Rectangle{ .x = 0, .y = 0, .width = virtual_width, .height = -virtual_height },
            rl.Rectangle{ .x = 0, .y = 0, .width = window_width, .height = window_height },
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
