const std = @import("std");
const constants = @import("./constants.zig");

const VisionMap = [constants.tiles_amount][constants.tiles_amount]bool; // true == visible

const Direction = enum {
    up,
    left,
    down,
    right,
};

pub const Rover = struct {
    x: u8,
    y: u8,
    battery: i8,
    direction: Direction,
    vision_map: VisionMap,

    pub fn move(self: *Rover, direction: Direction) void {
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

    pub fn scan(self: *Rover) void {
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
