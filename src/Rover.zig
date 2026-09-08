const std = @import("std");
const ritd = @import("./ritd.zig");

const VisionMap = [ritd.tiles_amount][ritd.tiles_amount]bool; // true == visible

const Direction = enum {
    up,
    left,
    down,
    right,
};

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
        switch (self.direction) { // undo rover's move
            .up => self.pos.y += 1,
            .left => self.pos.x += 1,
            .down => self.pos.y -= 1,
            .right => self.pos.x -= 1,
        }
    }

    pub fn scan(self: *Rover) void {
        self.battery -= 20;
        self.vision_map = @splat(@splat(false)); // reset the map
        self.vision_map[self.pos.x][self.pos.y] = true; // make origin of scan visible

        // How can optimize this?
        for (self.vision_map, 0..) |column, x| {
            for (column, 0..) |_, y| {
                switch (self.direction) {
                    .up => {
                        if (y < self.pos.y) {
                            const diff = self.pos.y - y;

                            if (x >= self.pos.x -| diff and x <= self.pos.x + diff) {
                                self.vision_map[x][y] = true;
                            }
                        }
                    },
                    .left => {
                        if (x < self.pos.x) {
                            const diff = self.pos.x - x;

                            if (y >= self.pos.y -| diff and y <= self.pos.y + diff) {
                                self.vision_map[x][y] = true;
                            }
                        }
                    },
                    .down => {
                        if (y > self.pos.y) {
                            const diff = y - self.pos.y;

                            if (x >= self.pos.x -| diff and x <= self.pos.x + diff) {
                                self.vision_map[x][y] = true;
                            }
                        }
                    },
                    .right => {
                        if (x > self.pos.x) {
                            const diff = x - self.pos.x;

                            if (y >= self.pos.y -| diff and y <= self.pos.y + diff) {
                                self.vision_map[x][y] = true;
                            }
                        }
                    },
                }
            }
        }
    }
};
