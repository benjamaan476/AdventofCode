const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const day = b.option(u8, "day", "Which day to run") orelse 1;

    var buf: [64]u8 = undefined;
    const path = std.fmt.bufPrint(&buf, "src/{}/root.zig", .{day}) catch return;

    const mod = b.addModule("day", .{
        .root_source_file = b.path(path),
        .target = target,
    });

    const exe = b.addExecutable(.{
        .name = "_2026",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "day", .module = mod },
            },
        }),
    });

    const test_file = b.option(bool, "test", "Run with test file") orelse false;
    const options = b.addOptions();
    options.addOption(u8, "day", day);
    options.addOption(bool, "test_file", test_file);

    mod.addOptions("config", options);

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }
}
