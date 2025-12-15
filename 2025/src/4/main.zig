const std = @import("std");

const data = @embedFile("data.txt");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};

    var count: u64 = 0;
    
    var rolls = std.AutoHashMap(struct {x: i64, y: i64}, void).init(gpa.allocator());
    defer rolls.deinit();

    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    var x: u64 = 0;
    while (lines.next()) |l| : (x += 1) {
        const line = std.mem.trimEnd(u8, l, "\r");
        for(line, 0..) |char, y| {
            if(char == '@') {
                try rolls.put(.{.x = @intCast(x), .y = @intCast(y)}, {});
            }
        }
    }

    const directions = [_]struct{x: i64, y: i64} {
        .{.x = -1, .y = -1},
        .{.x = 0, .y = -1},
        .{.x = 1, .y = -1},
        .{.x = -1, .y = 0},
        .{.x = 1, .y = 0},
        .{.x = -1, .y = 1},
        .{.x = 0, .y = 1},
        .{.x = 1, .y = 1},
    };

    var removed = false;
    while(!removed) {
        removed = true;
        var iter = rolls.keyIterator();
        while(iter.next()) |roll| {
            var neighbours: u8 = 0;
            for(directions) |dir| {
                if(rolls.contains(.{.x = roll.x + dir.x, .y = roll.y + dir.y})) {
                    neighbours += 1;
                }
            }
            if(neighbours < 4) {
                _ = rolls.remove(roll.*);
                removed = false;
                count += 1;
            }
        }
    }

    std.debug.print("Count: {}\n", .{count});
}
