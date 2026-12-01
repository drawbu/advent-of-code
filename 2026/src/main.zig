const std = @import("std");

const days = @import("days");
const utils = @import("utils.zig");

pub fn main(init: std.process.Init) !u8 {
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    const allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(allocator);
    const selected: ?u8 = if (args.len > 1) std.fmt.parseInt(u8, args[1], 10) catch {
        std.log.err("usage: {s} [day]", .{args[0]});
        return 2;
    } else null;

    var found = false;
    inline for (comptime std.meta.declarations(days)) |name| {
        const n = comptime std.fmt.parseInt(u8, name["day".len..], 10) catch unreachable;
        if (selected == null or selected == n) {
            found = true;
            const day = @field(days, name);
            try stdout.print("{s}: {any}\n", .{ name, try utils.solve(allocator, day.solution, day.data) });
            try stdout.flush();
        }
    }
    if (selected) |n| if (!found) {
        std.log.err("day {d} is not solved", .{n});
        return 1;
    };
    return 0;
}
