const std = @import("std");

const w = "roygbv";

pub fn main(init: std.process.Init) !void {
    // const alloc = init.arena.allocator();
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "inputs/day02.txt", init.arena.allocator(), .unlimited);
    // const input = "vvvvvv";

    // const chars: []const u8 = input;

    // for (input) |char| {
    //     std.debug.print("{c}\n", .{char});
    // }
    // std.debug.print("{s}", .{chars});
    // std.debug.print("{s}", .{input});

    const trimmed = std.mem.trimEnd(u8, input, "\n");

    const p1 = part1(trimmed);
    std.debug.print("{d}\n", .{p1});

    const p2 = part2(trimmed);
    std.debug.print("{d}", .{p2});
}

fn part1(input: []const u8) usize {
    var pos: usize = 0;
    for (input) |char| {
        pos += 1;
        while (w[pos % w.len] != char) {
            pos += 1;
        }
    }
    return pos;
}

// headache
fn part2(input: []const u8) usize {
    var counts: [6]usize = @splat(0);
    for (input) |c| {
        counts[std.mem.indexOfScalar(u8, w, c).?] += 1;
    }

    var current: usize = 0;
    var total: usize = 0;
    var left = input.len;
    while (left > 0) : (left -= 1) {
        for (0..6) |back| {
            const k = (current + 6 - back) % 6;
            if (counts[k] > 0) {
                counts[k] -= 1;
                total += 6 - back;
                current = k;
                break;
            }
        }
    }
    return total;
}
