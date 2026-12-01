const std = @import("std");

/// Usual answer of a day; `solution` may return any type.
pub const Solution = struct {
    part1: usize,
    part2: usize,
};

pub const Input = struct {
    lines: [][]u8,
    width: usize,
    height: usize,
    raw: []u8,
    alloc: std.mem.Allocator,

    /// Splits `raw` into mutable lines, ignoring one trailing newline.
    pub fn init(alloc: std.mem.Allocator, raw: []const u8) !Input {
        const text = if (std.mem.endsWith(u8, raw, "\n")) raw[0 .. raw.len - 1] else raw;
        const duped = try alloc.dupe(u8, text);
        errdefer alloc.free(duped);

        const lines = try alloc.alloc([]u8, std.mem.count(u8, text, "\n") + 1);
        errdefer alloc.free(lines);
        var it = std.mem.splitScalar(u8, duped, '\n');
        for (lines) |*line| line.* = @constCast(it.next().?);

        return .{
            .lines = lines,
            .width = lines[0].len,
            .height = lines.len,
            .raw = duped,
            .alloc = alloc,
        };
    }

    pub fn deinit(self: *Input) void {
        self.alloc.free(self.raw);
        self.alloc.free(self.lines);
    }
};

/// Calls `solution` on `text` split into an `Input`.
pub fn solve(alloc: std.mem.Allocator, comptime solution: fn (Input) anyerror!Solution, text: []const u8) !Solution {
    var input = try Input.init(alloc, text);
    defer input.deinit();
    return solution(input);
}
