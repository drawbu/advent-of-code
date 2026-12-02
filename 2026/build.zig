//! Each solved day is `src/dayNN.zig`, exposing `data` (its embedded input)
//! and `solution`. The days are discovered here and gathered into a generated
//! `days` module that `src/main.zig` iterates over.
//!
//!   zig build run [-- N]     solve every day, or day N
//!   zig build bench [-- N]   time every day, or day N
//!   zig build test           test every day
//!   zig build new -Dday=N    create day N from src/.template.zig
//!   -Dday=N                  restrict run, bench and test to day N

const std = @import("std");

const last_day = 12;

/// What the executable prints for each day: its solution or its timing.
pub const Mode = enum { run, bench };

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const day = b.option(u8, "day", "Restrict to this day, or the day `new` creates");
    if (day) |n| if (n < 1 or n > last_day) {
        std.log.err("-Dday must be within 1..{d}", .{last_day});
        std.process.exit(1);
    };

    const utils = b.createModule(.{
        .root_source_file = b.path("src/utils.zig"),
        .target = target,
        .optimize = optimize,
    });

    const days = b.createModule(.{ .target = target, .optimize = optimize });
    var days_zig: std.ArrayList(u8) = .empty;
    b.dependOnDirectoryContents(b.path("src"));
    for (1..last_day + 1) |n| {
        if (day) |d| if (d != n) continue;
        const name = b.fmt("day{d:0>2}", .{n});
        const file = b.fmt("src/{s}.zig", .{name});
        if (!exists(b, file)) continue;
        days.addImport(name, b.createModule(.{
            .root_source_file = b.path(file),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "utils.zig", .module = utils }},
        }));
        days_zig.print(b.allocator, "pub const {s} = @import(\"{s}\");\n", .{ name, name }) catch @panic("OOM");
    }
    days.root_source_file = b.addWriteFiles().add("days.zig", days_zig.items);

    for ([_]Mode{ .run, .bench }) |mode| {
        const options = b.addOptions();
        options.addOption(Mode, "mode", mode);
        const exe = b.addExecutable(.{
            .name = switch (mode) {
                .run => "aoc2026",
                .bench => "aoc2026-bench",
            },
            .root_module = b.createModule(.{
                .root_source_file = b.path("src/main.zig"),
                .target = target,
                .optimize = optimize,
                .imports = &.{
                    .{ .name = "days", .module = days },
                    .{ .name = "options", .module = options.createModule() },
                    .{ .name = "utils.zig", .module = utils },
                },
            }),
        });
        const install = b.addInstallArtifact(exe, .{});
        b.getInstallStep().dependOn(&install.step);
        const run = b.addRunArtifact(exe);
        run.addPassthruArgs();
        run.step.dependOn(&install.step);
        b.step(@tagName(mode), switch (mode) {
            .run => "Solve every day, or the one passed after --",
            .bench => "Time every day, or the one passed after --",
        }).dependOn(&run.step);
    }

    const test_step = b.step("test", "Run the tests");
    test_step.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = utils })).step);
    for (days.import_table.values()) |module| {
        test_step.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = module })).step);
    }

    b.step("new", "Create day -Dday from src/.template.zig").dependOn(scaffold(b, day));
}

/// Step writing `src/dayNN.zig` from the template, plus an empty input if missing.
fn scaffold(b: *std.Build, day: ?u8) *std.Build.Step {
    const n = day orelse return &b.addFail("`zig build new` needs -Dday=N").step;
    const name = b.fmt("day{d:0>2}", .{n});
    const file = b.fmt("src/{s}.zig", .{name});
    const input = b.fmt("src/input/{s}.txt", .{name});

    if (exists(b, file)) return &b.addFail(b.fmt("{s} already exists", .{file})).step;

    const update = b.addUpdateSourceFiles();
    const template = @embedFile("src/.template.zig");
    update.addBytesToSource(std.mem.replaceOwned(u8, b.allocator, template, "dayN", name) catch @panic("OOM"), file);
    // A missing directory cannot be watched; its creation shows up in `src`.
    if (exists(b, "src/input")) b.dependOnDirectoryContents(b.path("src/input"));
    if (!exists(b, input)) update.addBytesToSource("", input);
    return &update.step;
}

fn exists(b: *std.Build, sub_path: []const u8) bool {
    b.root.access(b.graph.io, sub_path, .{}) catch return false;
    return true;
}
