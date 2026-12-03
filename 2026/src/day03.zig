const std = @import("std");
const utils = @import("utils.zig");

pub const data = @embedFile("input/day03.txt");

pub fn is_square(map: []const []const u8, x: usize, y: usize, size: usize, rotation: usize) bool {
    return (map[y + rotation][x] & map[y + size][x + rotation] & map[y][x + size - rotation] & map[y + size - rotation][x + size] & 1) != 0;
}

pub fn solution(input: utils.Input) !utils.Solution {
    var sol = utils.Solution{ .part1 = 0, .part2 = 0 };
    for (0..input.height - 1) |y| {
        for (0..input.width - 1) |x| {
            for (1..@min(input.width - x, input.width - y)) |size| {
                sol.part1 += @intFromBool(is_square(input.lines, x, y, size, 0));
                for (0..size) |rotation|
                    sol.part2 += @intFromBool(is_square(input.lines, x, y, size, rotation));
            }
        }
    }
    return sol;
}

test "test input part 1" {
    try std.testing.expectEqual(1, (try utils.solve(std.testing.allocator, solution, "#...#\n.....\n.....\n.....\n#...#")).part1);
    try std.testing.expectEqual(1, (try utils.solve(std.testing.allocator, solution, ".#..#\n.....\n.....\n.#..#\n.....")).part1);
    try std.testing.expectEqual(1, (try utils.solve(std.testing.allocator, solution, ".....\n.....\n.##..\n.##..\n.....")).part1);
    try std.testing.expectEqual(1, (try utils.solve(std.testing.allocator, solution, "#.###\n.##.#\n##.##\n.#.#.\n.##.#")).part1);
    try std.testing.expectEqual(2, (try utils.solve(std.testing.allocator, solution, "#..#\n.##.\n.##.\n#..#")).part1);
    try std.testing.expectEqual(2, (try utils.solve(std.testing.allocator, solution, "#...#\n.....\n..#.#\n.....\n#.#.#")).part1);
    try std.testing.expectEqual(2, (try utils.solve(std.testing.allocator, solution, "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#")).part1);
    try std.testing.expectEqual(2, (try utils.solve(std.testing.allocator, solution, ".##..\n.##.#\n.....\n#.##.\n..##.")).part1);
    try std.testing.expectEqual(5, (try utils.solve(std.testing.allocator, solution, "#.#.#\n.....\n#.#.#\n.....\n#.#.#")).part1);
    try std.testing.expectEqual(30, (try utils.solve(std.testing.allocator, solution, "#####\n#####\n#####\n#####\n#####")).part1);
}

test "test input part 2" {
    try std.testing.expectEqual(1, (try utils.solve(std.testing.allocator, solution, "#...#\n.....\n.....\n.....\n#...#")).part2);
    try std.testing.expectEqual(1, (try utils.solve(std.testing.allocator, solution, ".#...\n....#\n.....\n#....\n...#.")).part2);
    try std.testing.expectEqual(1, (try utils.solve(std.testing.allocator, solution, "..#..\n.....\n#...#\n.....\n..#..")).part2);
    try std.testing.expectEqual(1, (try utils.solve(std.testing.allocator, solution, "....#..\n.......\n#......\n.......\n......#\n.......\n..#....")).part2);
    try std.testing.expectEqual(6, (try utils.solve(std.testing.allocator, solution, "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#")).part2);
    try std.testing.expectEqual(6, (try utils.solve(std.testing.allocator, solution, "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..")).part2);
    try std.testing.expectEqual(5, (try utils.solve(std.testing.allocator, solution, "#.###\n.##.#\n##.##\n.#.#.\n.##.#")).part2);
    try std.testing.expectEqual(196, (try utils.solve(std.testing.allocator, solution, "#######\n#######\n#######\n#######\n#######\n#######\n#######")).part2);
}

test "actual input" {
    const sol = try utils.solve(std.testing.allocator, solution, data);

    try std.testing.expectEqual(394, sol.part1);
    try std.testing.expectEqual(1968, sol.part2);
}
