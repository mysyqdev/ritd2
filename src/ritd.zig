//! ritd - short for "Rover In The Dark"
//! Constants and general-purpose structs and functions

pub const virtual_width = 128;
pub const virtual_height = 128;
pub const window_scale = 6;
pub const window_width = virtual_width * window_scale;
pub const window_height = virtual_height * window_scale;
pub const tile_size = 8;
pub const tiles_amount = virtual_width / tile_size;
pub const max_tiles = tiles_amount * tiles_amount;

pub const Position = struct {
    x: u8,
    y: u8,
};

pub fn checkCollision(pos1: Position, pos2: Position) bool {
    if (pos1.x == pos2.x and pos1.y == pos2.y) {
        return true;
    }
    return false;
}

pub const Direction = enum {
    up,
    left,
    down,
    right,
};
