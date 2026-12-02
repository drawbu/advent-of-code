const std = @import("std");
const utils = @import("utils.zig");

pub const data = @embedFile("input/day02.txt");

const Waypoint = enum {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,

    pub fn dist(self: Waypoint, to: Waypoint) usize {
        return (@as(usize, @backingInt(to)) + 6 - 1 - @backingInt(self)) % 6 + 1;
    }
};

pub fn solution(input: utils.Input) !utils.Solution {
    var sol = utils.Solution{ .part1 = 0, .part2 = 0 };

    var state: Waypoint = .red;
    var counts: std.EnumArray(Waypoint, usize) = .initFill(0);
    for (input.lines[0]) |c| {
        const waypoint: Waypoint = switch (c) {
            'r' => .red,
            'o' => .orange,
            'y' => .yellow,
            'g' => .green,
            'b' => .blue,
            'v' => .violet,
            else => unreachable,
        };
        sol.part1 += state.dist(waypoint);
        state = waypoint;
        counts.getPtr(waypoint).* += 1;
    }

    state = .red;
    for (0..6) |k| {
        const waypoint: Waypoint = @fromBackingInt(@intCast((6 - k) % 6));
        const count = counts.get(waypoint);
        if (count == 0) continue;
        sol.part2 += (count - 1) * 6 + state.dist(waypoint);
        state = waypoint;
    }

    return sol;
}

test "test input 1 part 1" {
    try std.testing.expectEqual(16, (try utils.solve(std.testing.allocator, solution, "obbvb")).part1);
    try std.testing.expectEqual(30, (try utils.solve(std.testing.allocator, solution, "vbgyor")).part1);
    try std.testing.expectEqual(35, (try utils.solve(std.testing.allocator, solution, "vvvvvv")).part1);
}

test "test input 1 part 2" {
    try std.testing.expectEqual(32, (try utils.solve(std.testing.allocator, solution, "rybryb")).part2);
    try std.testing.expectEqual(33, (try utils.solve(std.testing.allocator, solution, "vrvbvg")).part2);
    try std.testing.expectEqual(55, (try utils.solve(std.testing.allocator, solution, "groovyyoyo")).part2);
    try std.testing.expectEqual(103, (try utils.solve(std.testing.allocator, solution, "roygbvroygbvroygbv")).part2);
}

test "actual input" {
    const sol = try utils.solve(std.testing.allocator, solution, data);

    try std.testing.expectEqual(3773, sol.part1);
    try std.testing.expectEqual(6151, sol.part2);
}
