const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const alloc = init.arena.allocator();
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, "inputs/day03.txt", alloc, .unlimited);
    std.debug.print("{d}\n", .{part1(input)});
    std.debug.print("{d}\n", .{part2(input)});
}

fn part1(input: []const u8) usize {
    // cheated a bit finding to size of the input in python
    const s = 141;
    var grid: [s * s]u8 = undefined;

    var i: usize = 0;
    for (input) |char| {
        if (char == '\n') continue;
        grid[i] = char;
        i += 1;
    }

    var count: usize = 0;

    for (0..s) |r| {
        for (0..s) |c| {
            for (1..@min(s - r, s - c)) |size| {
                if (grid[r * s + c] == '#' and
                    grid[r * s + c + size] == '#' and
                    grid[(r + size) * s + c] == '#' and
                    grid[(r + size) * s + c + size] == '#')
                {
                    count += 1;
                }
            }
        }
    }

    return count;
}

// two corners A, B
// vector distance = (x2 - x1, y2 - y1)
// rotate 90degrees = (y1 - y2, x1 - x2)
// other corners C = B + rotated vect dist, D = A + rotated vectdist

fn part2(input: []const u8) usize {
    const s = 141;
    var grid: [s * s]u8 = undefined;

    var i: usize = 0;
    for (input) |char| {
        if (char == '\n') continue;
        grid[i] = char;
        i += 1;
    }

    var count: usize = 0;
    const w: isize = @intCast(s);
    const h: isize = @intCast(s);

    for (0..grid.len) |a| {
        if (grid[a] != '#') continue;

        const ax: isize = @intCast(a % s);
        const ay: isize = @intCast(a / s);

        for (0..grid.len) |b| {
            if (grid[b] != '#' or a == b) {
                continue;
            }

            const bx: isize = @intCast(b % s);
            const by: isize = @intCast(b / s);

            const dx = bx - ax;
            const dy = by - ay;

            const cx = bx - dy;
            const cy = by + dx;
            const ex = ax - dy;
            const ey = ay + dx;

            if (cx < 0 or cx >= w or cy < 0 or cy >= h) {
                continue;
            }
            if (ex < 0 or ex >= w or ey < 0 or ey >= h) {
                continue;
            }

            const c: usize = @intCast(cy * w + cx);
            const d: usize = @intCast(ey * w + ex);

            if (grid[c] != '#' or grid[d] != '#') {
                continue;
            }

            if (a > b or a > c or a > d) {
                continue;
            }

            count += 1;
        }
    }

    return count;
}
