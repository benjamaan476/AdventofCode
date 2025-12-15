const std = @import("std");

const data = @embedFile("data.txt");

const coord = struct {
    x: u64,
    y: u64
};

pub fn main() !void {
    var count: u64 = 0;

    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    var splitters = std.AutoArrayHashMap(coord, bool).init(allocator);
    defer splitters.deinit();

        var start: coord = undefined;

        var line_count: u64 = 0;

    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    var i: u64 = 0;
    while (lines.next()) |l| : (i += 1) {
        line_count += 1;
        const line = std.mem.trimEnd(u8, l, "\r");

        for(line, 0..) |ll, j| {
            if(ll == '^') {
                try splitters.put(.{.x = j, .y = i}, false);
            } else if (ll == 'S') {
                start = .{.x = j, .y = i};
            }
        }
    }

    var pos: std.ArrayList(coord) = .empty;
    try pos.append(allocator, .{.x = start.x, .y = start.y + 1});
    std.debug.print("Start: {any}\n", .{start});

    while(pos.pop()) |p| {
        if(splitters.getPtr(p)) |splitter| {
            if(!splitter.*) {
                splitter.* = true;
                std.debug.print("Found splitter: {any}\n", .{p});
                try pos.append(allocator, .{.x = p.x - 1, .y = p.y});
                try pos.append(allocator, .{.x = p.x + 1, .y = p.y});
                count += 1;
            }
        } else {
            if(p.y + 1 >= line_count) continue;
            try pos.append(allocator, .{.x = p.x, .y = p.y + 1});
        }
    }

    std.debug.print("Count: {}\n", .{count});
}
