const std = @import("std");

const data = @embedFile("data.txt");

pub fn main() !void {
    var count: u64 = 0;

    var gpa = std.heap.GeneralPurposeAllocator(.{}){};

    var op: std.ArrayList(u8) = .empty;
    defer op.deinit(gpa.allocator());

    var puz_lines: std.ArrayList([]const u8) = .empty;

    var line_len: u64 = 0;
    {
    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    while (lines.next()) |l| {
        const line = std.mem.trimEnd(u8, l, "\r");
        line_len = line.len;
        if(std.mem.indexOfAny(u8, line, "*+") == null) {
            try puz_lines.append(gpa.allocator(), line);
            continue;
        }
        var line_iter = std.mem.tokenizeScalar(u8, line, ' ');
        while(line_iter.next()) |iter| {
            try op.append(gpa.allocator(), if(iter[0] == '*') 1 else 0);
        }
    }
    }

    var col: std.ArrayList(u64) = .empty;
    defer col.deinit(gpa.allocator());
    for(op.items) |item| {
        try col.append(gpa.allocator(), item);
    }

    var cols: std.ArrayList(std.ArrayList([]const u8)) = .empty;
    defer cols.deinit(gpa.allocator());

    for(0..op.items.len) |_| {
        try cols.append(gpa.allocator(), .empty);
    }

    {
    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    while (lines.next()) |l| {
        const line = std.mem.trimEnd(u8, l, "\r");
        if(std.mem.indexOfAny(u8, line, "*+") != null) continue;

        var line_iter = std.mem.tokenizeScalar(u8, line, ' ');
        var i: u64 = 0;
        while(line_iter.next()) |iter| : (i += 1) {
            try cols.items[i].append(gpa.allocator(), iter);
            const num = try std.fmt.parseInt(u64, iter, 10);
            if(op.items[i] == 1) {
                col.items[i] *= num;
            } else {
                col.items[i] += num;
            }
        }
    }
    }
    
    for(col.items) |item| {
        count += item;
    }

    std.debug.print("Count: {}\n", .{count});

    count = 0;


    {

        var op_idx: u64 = 0;
        var op_count: u64 = op.items[op_idx];
        for(0..line_len) |i| {
            var accum: std.ArrayList(u8) = .empty;
            for(puz_lines.items) |line| {
                if(line[i] != ' ') {
                    try accum.append(gpa.allocator(), line[i]);
                }
            }

            // std.debug.print("Accum {s}\n", .{accum.items});
            if(accum.items.len == 0) {
                // std.debug.print("Sum {}\n", .{op_count});
                count += op_count;
                op_idx += 1;
                op_count = op.items[op_idx];
                continue;
            }
            var num: u64 = 0;
            for(accum.items, 0..) |acc, ii| {
                num += (acc - '0') * std.math.pow(u64, 10, accum.items.len - 1 - ii);
            }
            // std.debug.print("Num {}\n", .{num});
            if(op.items[op_idx] == 1) {
                op_count *= num;
            } else {
                op_count += num;
            }
        }
                count += op_count;
    }

    std.debug.print("Count: {}\n", .{count});
}
