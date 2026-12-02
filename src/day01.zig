const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const alloc = init.arena.allocator();
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "inputs/day01.txt", init.arena.allocator(), .unlimited);

    var counts: std.AutoHashMap(i64, usize) = .init(alloc);
    var lines = std.mem.tokenizeScalar(u8, input, '\n');

    while (lines.next()) |line| {
        const n = try std.fmt.parseInt(i64, line, 10);
        const entry = try counts.getOrPut(n);
        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }
        entry.value_ptr.* += 1;
    }

    const Entry = struct {
        number: i64,
        count: usize,
    };

    var entries: std.ArrayList(Entry) = .empty;

    var iter = counts.iterator();
    while (iter.next()) |kv| {
        try entries.append(alloc, .{
            .number = kv.key_ptr.*,
            .count = kv.value_ptr.*,
        });
    }

    std.mem.sort(Entry, entries.items, {}, struct {
        fn lessThan(_: void, a: Entry, b: Entry) bool {
            return a.count > b.count;
        }
    }.lessThan);

    const top = entries.items[0..3];
    const bottom = entries.items[entries.items.len - 3 ..];
    const part1 = top[0].number * top[1].number * top[2].number;
    const part2 = bottom[0].number * bottom[1].number * bottom[2].number;

    std.debug.print("{}\n", .{part1});
    std.debug.print("{}", .{part2});
}
