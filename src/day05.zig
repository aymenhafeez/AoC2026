const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const alloc = init.arena.allocator();
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "inputs/day05.txt", alloc, .unlimited);

    var buttons: std.ArrayList([]const u8) = .empty;
    var tokens = std.mem.tokenizeAny(u8, input, " \n");
    while (tokens.next()) |tok| {
        try buttons.append(alloc, tok[1 .. tok.len - 1]);
    }

    std.debug.print("{d}\n", .{try part1(alloc, buttons.items)});
    std.debug.print("{d}\n", .{try part2(alloc, buttons.items)});
}

fn press(alloc: std.mem.Allocator, b: []const u8, value: u64) !u64 {
    const digits = try std.fmt.allocPrint(alloc, "{d}", .{value});

    if (std.mem.eql(u8, b, "oct")) {
        const octal = try std.fmt.allocPrint(alloc, "{o}", .{value});
        return std.fmt.parseInt(u64, octal, 10);
    }
    if (std.mem.eql(u8, b, "bksp")) {
        return value / 10;
    }
    if (b[0] == '*') {
        return value * try std.fmt.parseInt(u64, b[1..], 10);
    }
    if (b[0] == '/') {
        return value / try std.fmt.parseInt(u64, b[1..], 10);
    }
    if (std.mem.indexOf(u8, b, "->")) |arrow| {
        const replaced = try std.mem.replaceOwned(u8, alloc, digits, b[0..arrow], b[arrow + 2 ..]);
        return std.fmt.parseInt(u64, replaced, 10);
    }

    const appended = try std.fmt.allocPrint(alloc, "{s}{s}", .{ digits, b });
    return std.fmt.parseInt(u64, appended, 10);
}

fn part1(alloc: std.mem.Allocator, buttons: []const []const u8) !u64 {
    var reached: std.AutoHashMapUnmanaged(u64, void) = .empty;
    try reached.put(alloc, 0, {});

    for (buttons) |first| {
        const v1 = try press(alloc, first, 0);
        try reached.put(alloc, v1, {});
        for (buttons) |second| {
            const v2 = try press(alloc, second, v1);
            try reached.put(alloc, v2, {});
            for (buttons) |third| {
                const v3 = try press(alloc, third, v2);
                try reached.put(alloc, v3, {});
            }
        }
    }

    var total: u64 = 0;
    var it = reached.keyIterator();
    while (it.next()) |v| total += v.*;

    return total;
}

fn part2(alloc: std.mem.Allocator, buttons: []const []const u8) !u64 {
    var reached: [10000]bool = @splat(false);
    reached[0] = true;

    var found_new = true;
    while (found_new) {
        found_new = false;
        for (0..10000) |value| {
            if (!reached[value]) continue;
            for (buttons) |button| {
                const v = try press(alloc, button, value);
                if (v > 9999 or reached[v]) continue;
                reached[v] = true;
                found_new = true;
            }
        }
    }

    var total: u64 = 0;
    for (0..10000) |value| {
        if (reached[value]) total += value;
    }

    return total;
}
