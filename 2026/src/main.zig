const std = @import("std");

const days = @import("days");
const utils = @import("utils.zig");

/// Command line `[--bench] [day...]`, in any order.
const Args = struct {
    /// Print each day's timing instead of its solution.
    bench: bool = false,
    /// Empty selects every solved day.
    days: std.bit_set.Integer(256) = .empty,

    /// Returns null on an argument that is neither `--bench` nor a day.
    fn parse(args: []const [:0]const u8) ?Args {
        var self: Args = .{};
        for (args) |arg| {
            if (std.mem.eql(u8, arg, "--bench")) {
                self.bench = true;
            } else {
                self.days.set(std.fmt.parseInt(u8, arg, 10) catch return null);
            }
        }
        return self;
    }
};

pub fn main(init: std.process.Init) !u8 {
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    const allocator = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(allocator);
    const args = Args.parse(argv[1..]) orelse {
        std.log.err("usage: {s} [--bench] [day...]", .{argv[0]});
        return 2;
    };

    var missing = args.days;
    var ran: usize = 0;
    var total: std.Io.Duration = .zero;
    inline for (comptime std.meta.declarations(days)) |name| {
        const n = comptime std.fmt.parseInt(u8, name["day".len..], 10) catch unreachable;
        if (args.days.count() == 0 or args.days.isSet(n)) {
            missing.unset(n);
            ran += 1;
            const day = @field(days, name);
            if (args.bench) {
                const start: std.Io.Timestamp = .now(init.io, .awake);
                std.mem.doNotOptimizeAway(try utils.solve(allocator, day.solution, day.data));
                const elapsed = start.untilNow(init.io, .awake);
                total.nanoseconds += elapsed.nanoseconds;
                try stdout.print("{s}: {f}\n", .{ name, elapsed });
            } else {
                try stdout.print("{s}: {any}\n", .{ name, try utils.solve(allocator, day.solution, day.data) });
            }
            try stdout.flush();
        }
    }
    if (missing.findFirstSet()) |n| {
        std.log.err("day {d} is not solved", .{n});
        return 1;
    }
    if (args.bench and ran > 1) {
        try stdout.print("total: {f}\n", .{total});
        try stdout.flush();
    }
    return 0;
}
