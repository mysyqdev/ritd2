const ritd = @import("ritd.zig");
const Position = ritd.Position;
const Direction = ritd.Direction;

pub const Rock = struct {
    pos: Position,

    pub fn handleCollision(self: *Rock, direction: Direction) void {
        switch (direction) {
            .up => self.pos.y -= 1,
            .left => self.pos.x -= 1,
            .down => self.pos.y += 1,
            .right => self.pos.x += 1,
        }
    }

    pub fn predictDisplacement(self: Rock, direction: Direction) Position {
        var nextPos = self.pos;
        switch (direction) {
            .up => nextPos.y -= 1,
            .left => nextPos.x -= 1,
            .down => nextPos.y += 1,
            .right => nextPos.x += 1,
        }
        return nextPos;
    }
};
