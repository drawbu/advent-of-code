const std = @import("std");
const utils = @import("utils.zig");

pub const data = @embedFile("input/day02.txt");

pub fn solution(input: utils.Input) !utils.Solution {
    var sol = utils.Solution{ .part1 = 0, .part2 = 0 };

    var state: usize = 0;
    var counts: [6]usize = @splat(0);
    for (input.lines[0]) |c| {
        const waypoint: usize = switch (c) {
            'r' => 0,
            'o' => 1,
            'y' => 2,
            'g' => 3,
            'b' => 4,
            'v' => 5,
            else => unreachable,
        };
        sol.part1 += (waypoint + 6 - 1 - state) % 6 + 1;
        state = waypoint;
        counts[waypoint] += 1;
    }

    state = 0;
    for (0..6) |k| {
        const waypoint = (6 - k) % 6;
        const count = counts[waypoint];
        if (count == 0) continue;
        sol.part2 += (count - 1) * 6 + (waypoint + 6 - 1 - state) % 6 + 1;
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
