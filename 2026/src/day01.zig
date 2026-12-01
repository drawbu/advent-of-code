const std = @import("std");
const utils = @import("utils.zig");

pub const data = @embedFile("input/day01.txt");

pub fn solution(input: utils.Input) !utils.Solution {
    var counts: [1000]u10 = @splat(0);
    for (input.lines) |line|
        counts[try std.fmt.parseInt(u10, line, 10)] += 1;

    var sol = utils.Solution{ .part1 = 1, .part2 = 1 };
    for (0..3) |_| {
        var max: ?usize = null;
        var min: ?usize = null;

        for (counts, 0..) |c, i| {
            if (c == 0) continue;
            if (max == null or c > counts[max.?]) max = i;
            if (min == null or c < counts[min.?]) min = i;
        }

        sol.part1 *= max.?;
        sol.part2 *= min.?;
        counts[max.?] = 0;
        counts[min.?] = 0;
    }
    return sol;
}

test "test input" {
    const test_input =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;
    const sol = try utils.solve(std.testing.allocator, solution, test_input);

    try std.testing.expectEqual(186276, sol.part1);
    try std.testing.expectEqual(193050, sol.part2);
}

test "actual input" {
    const sol = try utils.solve(std.testing.allocator, solution, data);

    try std.testing.expectEqual(558775350, sol.part1);
    try std.testing.expectEqual(85599756, sol.part2);
}
