const std = @import("std");
const rl = @import("raylib");

pub fn main() void {
    std.debug.print("salem alem!\n", .{});

    rl.InitWindow(500, 500, "Salem");
    defer rl.CloseWindow();

    while (!rl.WindowShouldClose()) {
        rl.BeginDrawing();
        defer rl.EndDrawing();
        rl.ClearBackground(rl.GREEN);
    }
}
