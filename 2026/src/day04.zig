const std = @import("std");
const utils = @import("utils.zig");

pub const data = @embedFile("input/day04.txt");

fn check_offsets(tag: []const u8, len: usize, i: usize) bool {
    const n = tag.len / len;
    var c = tag[i];
    for (0..n + 1) |j| {
        const start = len * j + i;
        if (start >= tag.len) break;
        const c1 = tag[start];
        if (c1 == c) continue;
        if (c1 == '?') continue;
        if (c == '?') {
            c = c1;
            continue;
        }
        return false;
    }
    return true;
}

fn price(tag: []const u8) usize {
    a: for (1..tag.len + 1) |len| {
        for (0..len) |j|
            if (!check_offsets(tag, len, j))
                continue :a;
        return len;
    }
    unreachable;
}

pub fn solution(input: utils.Input) !utils.Solution {
    var sol = utils.Solution{ .part1 = 0, .part2 = 0 };

    var full: std.ArrayList(u8) = .empty;
    try full.ensureTotalCapacity(input.alloc, input.raw.len);
    defer full.deinit(input.alloc);

    for (input.lines) |line| {
        const p = price(line);
        sol.part1 += p;
        full.appendSliceAssumeCapacity(line);
    }

    sol.part2 = price(full.items);

    return sol;
}

test "test input" {
    try std.testing.expectEqual(16, (try utils.solve(std.testing.allocator, solution,
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
    )).part1);

    try std.testing.expectEqual(16, (try utils.solve(std.testing.allocator, solution,
        \\rro??
        \\?g
        \\?g???
        \\??r?????
        \\??g?
        \\??
        \\yy?v?o
        \\???v
        \\b?g??
        \\?y??v?or
        \\????r?o
        \\??
        \\?????
        \\?r??v?r
    )).part2);
}

test "actual input" {
    const sol = try utils.solve(std.testing.allocator, solution, data);

    try std.testing.expectEqual(7862, sol.part1);
    try std.testing.expectEqual(1749, sol.part2);
}
