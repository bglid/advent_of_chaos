const std = @import("std");
const info = std.log.info;

pub fn unfurl_coord(pos_val: usize, width: usize) struct { i32, i32 } {
    return .{ @intCast(pos_val / width), @intCast(pos_val % width) };
}

pub fn check_coord(a: i32, b: i32, width: usize, data: []u8) bool {
    if (a < 0 or b < 0) return false;
    const row: usize = @intCast(a);
    const col: usize = @intCast(b);

    // bounds
    if (col >= width or row >= data.len / width) return false;

    return data[row * width + col] == '#';
}

// first zig :)
pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    var args_iter = try init.minimal.args.iterateAllocator(init.gpa);
    defer args_iter.deinit();

    // Trying to read in the fixed size of the input to alloc mem
    _ = args_iter.next(); // skipping .exe
    const path = args_iter.next() orelse return error.MissingFilePath;
    const cwd = std.Io.Dir.cwd();
    const stat = try cwd.statFile(init.io, path, .{});
    const size = stat.size;
    const buf = try allocator.alloc(u8, @intCast(size));

    const readfile = try cwd.readFile(init.io, path, buf);
    var index: usize = 0;

    // getting the width
    var width: usize = 0;
    for (readfile, 0..) |line, i| {
        if (line == '\n') {
            width = i;
            break;
        }
    }

    for (readfile) |item| {
        if (item != '\n' and item != '\r') {
            buf[index] = item;
            index += 1;
        }
    }
    // these are the raw strings
    const flatbuf = buf[0..index];

    // this is an array of just the positions idxs, shorter than flatbuf
    const pos_array = try allocator.alloc(usize, flatbuf.len);
    var pos_idx: usize = 0;
    for (flatbuf, 0..) |val, i| {
        if (val == '#') {
            pos_array[pos_idx] = i;
            pos_idx += 1;
        }
    }
    const positions = pos_array[0..pos_idx];

    // vars for coords
    var count_squares: usize = 0;
    var j: usize = 0;
    var ar: i32 = 0;
    var ac: i32 = 0;
    var br: i32 = 0;
    var bc: i32 = 0;
    var dr: i32 = 0;
    var dc: i32 = 0;
    var turn_r: i32 = 0;
    var turn_c: i32 = 0;

    for (positions, 1..) |position, j_idx| {
        j = j_idx;
        ar, ac = unfurl_coord(position, width);
        while (j < positions.len) : (j += 1) { // interesting syntax...
            br, bc = unfurl_coord(positions[j], width);
            dr = ar - br;
            dc = ac - bc;
            turn_r = dc;
            turn_c = -dr;
            if (check_coord(ar + turn_r, ac + turn_c, width, flatbuf) and (check_coord(br + turn_r, bc + turn_c, width, flatbuf))) {
                count_squares += 1;
            }
        }
    }
    info("{d}", .{count_squares / 2});
}
