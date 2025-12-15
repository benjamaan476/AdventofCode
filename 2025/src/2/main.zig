const std = @import("std");
const Regex = @import("regex").Regex;

const data = @embedFile("data.txt");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();

    var patterns: std.ArrayList(struct { Regex, usize }) = .empty;
    for (0..11) |i| {
        var buf: [128]u8 = undefined;
        const write = try std.fmt.bufPrint(&buf, "^(\\d{{{}}})\\1+$", .{i});
        std.debug.print("Pattern: {s}\n", .{write});

        try patterns.append(gpa.allocator(), .{ try Regex.compile(gpa.allocator(), write), i });
    }

    defer patterns.deinit(gpa.allocator());
    defer for (patterns.items) |*pattern| {
        var regex, _ = pattern.*;
        regex.deinit();
    };

    var count: u64 = 0;
    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    while (lines.next()) |l| {
        const line = std.mem.trimEnd(u8, l, "\r");
        var iter = std.mem.tokenizeScalar(u8, line, ',');
        while (iter.next()) |range| {
            // std.debug.print("Range: {s}\n", .{range});
            var range_iter = std.mem.tokenizeScalar(u8, range, '-');
            const start_str = range_iter.next().?;
            const finish_str = range_iter.next().?;

            const start = try std.fmt.parseInt(u64, start_str, 10);
            const finish = try std.fmt.parseInt(u64, finish_str, 10) + 1;

            for (start..finish) |i| {
                var buf: [128]u8 = undefined;
                const input = std.fmt.printInt(&buf, i, 10, .lower, .{});

                for (patterns.items) |regex| {
                    const reg, _ = regex;
                    if (try reg.isMatch(buf[0..input])) {
                        count += i;
                        break;
                    }
                }
            }
        }
    }

    std.debug.print("Count: {}\n", .{count});
}
