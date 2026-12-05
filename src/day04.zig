const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const alloc = init.arena.allocator();
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "inputs/day04.txt", alloc, .unlimited);
    std.debug.print("{d}\n", .{part1(input)});
    std.debug.print("{d}\n", .{try part2(alloc, input)});
}

fn part1(input: []const u8) usize {
    var total: usize = 0;
    var lines = std.mem.tokenizeScalar(u8, input, '\n');

    while (lines.next()) |line| {
        for (1..line.len + 1) |size| {
            var works = true;
            for (0..line.len) |i| {
                if (line[i] == '?') continue;

                var j = i + size;
                while (j < line.len) : (j += size) {
                    if (line[j] != '?' and line[j] != line[i]) {
                        works = false;
                    }
                }
            }
            if (works) {
                total += size;
                break;
            }
        }
    }

    return total;
}

fn part2(alloc: std.mem.Allocator, input: []const u8) !usize {
    var line: std.ArrayList(u8) = .empty;
    for (input) |char| {
        if (char == '\n') continue;
        try line.append(alloc, char);
    }

    for (1..line.items.len + 1) |size| {
        var works = true;
        for (0..line.items.len) |i| {
            if (line.items[i] == '?') continue;

            var j = i + size;
            while (j < line.items.len) : (j += size) {
                if (line.items[j] != '?' and line.items[j] != line.items[i]) {
                    works = false;
                    break;
                }
            }
            if (!works) break;
        }
        if (works) {
            return size;
        }
    }

    return line.items.len;
}
