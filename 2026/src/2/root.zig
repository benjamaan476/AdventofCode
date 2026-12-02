const std = @import("std");

const config = @import("config");
const source = if (config.test_file) @embedFile("test") else @embedFile("source");

const Colour = enum(u8) {
    red = 0,
    orange = 1,
    yellow = 2,
    green = 3,
    blue = 4,
    violet = 5,

    pub fn add(c: Colour, val: u64) u64 {
        return if (@rem(val, 6) < @intFromEnum(c))
            6 * @divFloor(val, 6) + @intFromEnum(c)
        else
            6 * @divFloor(val + 6, 6) + @intFromEnum(c);
    }
};

pub fn part_1(init: std.process.Init) !u64 {
    _ = init;
    var result: u64 = 0;

    for (source) |ch| {
        result = switch (ch) {
            'r' => Colour.add(.red, result),
            'o' => Colour.add(.orange, result),
            'y' => Colour.add(.yellow, result),
            'g' => Colour.add(.green, result),
            'b' => Colour.add(.blue, result),
            'v' => Colour.add(.violet, result),
            else => return result,
        };
    }
    return result;
}

const ColorSorted = enum(u8) {
    red = 0,
    violet,
    blue,
    green,
    yellow,
    orange,

    fn cast(ch: u8) ColorSorted {
        return switch (ch) {
            'r' => .red,
            'o' => .orange,
            'y' => .yellow,
            'g' => .green,
            'b' => .blue,
            'v' => .violet,
            else => unreachable,
        };
    }
};

fn less(_: void, a: u8, b: u8) bool {
    const aa: ColorSorted = .cast(a);
    const bb: ColorSorted = .cast(b);

    return @intFromEnum(aa) < @intFromEnum(bb);
}

pub fn part_2(init: std.process.Init) !u64 {
    _ = init;

    var copy: [source.len]u8 = undefined;
    @memcpy(&copy, source);
    std.debug.print("{s}\n", .{copy});
    _ = std.sort.heap(u8, copy[0 .. copy.len - 1], {}, less);
    std.debug.print("{s}\n", .{copy});

    var result: u64 = 0;

    for (copy[0 .. copy.len - 1]) |ch| {
        result = switch (ch) {
            'r' => Colour.add(.red, result),
            'o' => Colour.add(.orange, result),
            'y' => Colour.add(.yellow, result),
            'g' => Colour.add(.green, result),
            'b' => Colour.add(.blue, result),
            'v' => Colour.add(.violet, result),
            else => return result,
        };
    }
    return result;
}
