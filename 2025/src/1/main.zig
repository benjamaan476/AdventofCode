const std = @import("std");

const data = @embedFile("data.txt");

pub fn main() !void {
    var count: u64 = 0;
    _ = &count;

    var value: i16 = 50;
    // var old_value: i16 = 50;

    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    while (lines.next()) |l| {
        const line = std.mem.trimEnd(u8, l, "\r");
        var val = try std.fmt.parseInt(i16, line[1..], 10);

        count += @intCast(@divFloor(val, 100));
        val = @rem(val, 100);

        const skip = value == 0;

        if (line[0] == 'L') {
            value -= val;
        } else {
            value += val;
        }

        if (value == 0) {
            count += 1;
        }

        while (value < 0) {
            value = 100 + value;
            if (!skip)
                count += 1;
        }

        while (value > 99) {
            value = value - 100;
            if (!skip)
                count += 1;
        }
    }

    std.debug.print("Count: {}\n", .{count});
}
