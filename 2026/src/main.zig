const std = @import("std");
const Io = std.Io;

const day = @import("day");

pub fn main(init: std.process.Init) !void {
    const part_1 = try day.part_1(init);
    const part_2 = try day.part_2(init);

    std.debug.print("Part 1: {}\n", .{part_1});
    std.debug.print("Part 2: {}\n", .{part_2});
}
