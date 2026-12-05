const std = @import("std");
const utils = @import("utils.zig");

pub const data = @embedFile("input/day05.txt");

const Op = union(enum) {
    num: u8,
    mul: u8,
    div: u8,
    replace: [2]u8,
    octal,
    backspace,
};

fn apply_op(num: usize, op: Op) !?usize {
    var buf: [5]u8 = undefined;
    var res = num;
    switch (op) {
        .num => |n| res = res * 10 + (n - '0'),
        .mul => |n| res *= (n - '0'),
        .div => |n| res /= (n - '0'),
        .replace => |n| {
            const str = try std.fmt.bufPrint(&buf, "{}", .{res});
            std.mem.replaceScalar(u8, str, n[0], n[1]);
            res = try std.fmt.parseInt(u64, str, 10);
        },
        .octal => {
            const str = try std.fmt.bufPrint(&buf, "{o}", .{res});
            res = try std.fmt.parseInt(u64, str, 10);
        },
        .backspace => res /= 10,
    }
    return if (res < 10_000) res else null;
}

fn solve_rec(alloc: std.mem.Allocator, ops: []const Op, set: *std.AutoArrayHashMapUnmanaged(usize, void), limit: ?usize, sum: usize) !void {
    if (limit) |lim| if (lim == 0) return;
    const next_lim = if (limit) |lim| lim - 1 else null;

    for (ops) |op1| {
        if (try apply_op(sum, op1)) |res| {
            if (limit == null and set.contains(res)) continue;
            try set.put(alloc, res, {});
            try solve_rec(alloc, ops, set, next_lim, res);
        }
    }
}

fn solve(alloc: std.mem.Allocator, ops: []const Op, limit: ?usize) !usize {
    var set: std.AutoArrayHashMapUnmanaged(usize, void) = .empty;
    defer set.deinit(alloc);

    try solve_rec(alloc, ops, &set, limit, 0);

    var res: usize = 0;
    for (set.keys()) |k| res += k;
    return res;
}

pub fn solution(input: utils.Input) !utils.Solution {
    var ops: std.ArrayList(Op) = .empty;
    defer ops.deinit(input.alloc);

    var it = std.mem.splitScalar(u8, input.raw, ' ');
    while (it.next()) |op| {
        try ops.append(input.alloc, switch (op[1]) {
            '*' => .{ .mul = op[2] },
            '/' => .{ .div = op[2] },
            'o' => .octal,
            'b' => .backspace,
            else => if (std.mem.find(u8, op, "-")) |i|
                .{ .replace = .{ op[1], op[i + 2] } }
            else
                .{ .num = op[1] },
        });
    }

    return .{
        .part1 = try solve(input.alloc, ops.items, 3),
        .part2 = try solve(input.alloc, ops.items, null),
    };
}

test "test input" {
    const test_input =
        \\[9] [*9] [/2] [1->9] [oct] [bksp]
    ;
    const sol = try utils.solve(std.testing.allocator, solution, test_input);

    try std.testing.expectEqual(4268, sol.part1);
    try std.testing.expectEqual(35332647, sol.part2);
}

test "actual input" {
    const sol = try utils.solve(std.testing.allocator, solution, data);

    try std.testing.expectEqual(26341, sol.part1);
    try std.testing.expectEqual(40190719, sol.part2);
}
