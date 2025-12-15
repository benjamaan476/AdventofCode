const std = @import("std");

const data = @embedFile("data.txt");

const Coord = struct {
    x: i64,
    y: i64
};

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    var count: i64 = 0;

    var coords: std.ArrayList(Coord) = .empty;

    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    while (lines.next()) |l| {
        const line = std.mem.trimEnd(u8, l, "\r");
        var line_iter = std.mem.tokenizeScalar(u8, line, ',');

        const x = try std.fmt.parseInt(i64, line_iter.next().?, 10);
        const y = try std.fmt.parseInt(i64, line_iter.next().?, 10);

        try coords.append(allocator, .{.x = x, .y = y});
    }

    // std.debug.print("Coords: {any}\n", .{coords.items});
    var largest: i64 = 0;

    for(coords.items, 0..) |coord, i| {
        for(coords.items, 0..) |other, j| {
            if(i == j) continue;

            const num: i64 = @intCast(@abs(other.x - coord.x + 1) * @abs(other.y - coord.y + 1));
            if(num > largest) {
                largest = num;
            }
        }
    }
    count = largest;
    std.debug.print("Count: {}\n", .{count});
}
