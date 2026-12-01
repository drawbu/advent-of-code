const std = @import("std");
const utils = @import("utils.zig");

pub const data = @embedFile("input/dayN.txt");

pub fn solution(input: utils.Input) !utils.Solution {
    for (input.lines) |line| {
        _ = line;
    }
    return .{ .part1 = 0, .part2 = 0 };
}

test "test input" {
    const test_input =
        \\
    ;
    const sol = try utils.solve(std.testing.allocator, solution, test_input);

    _ = sol;
    // try std.testing.expectEqual(3, sol.part1);
    // try std.testing.expectEqual(6, sol.part2);
}

test "actual input" {
    const sol = try utils.solve(std.testing.allocator, solution, data);

    _ = sol;
    // try std.testing.expectEqual(69, sol.part1);
    // try std.testing.expectEqual(420, sol.part2);
}
