const std = @import("std");

const data = @embedFile("data.txt");

fn find_max(haystack: []const u8) struct {usize, u8} {
    return .{std.mem.indexOfMax(u8, haystack), std.mem.max(u8, haystack)};
}

pub fn main() !void {
    var count: u64 = 0;
    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    while (lines.next()) |l| {
        const line = std.mem.trimEnd(u8, l, "\r");

        var buff: [12]u8 = undefined;
        var buff_ind: u8 = 0;
        var max_index: usize = 0;

        // std.debug.print("Line {s}\n", .{line});
        for(line) |_| {
            if(buff_ind > 11) break;
            if(line.len - max_index < 11 - buff_ind) break;

            const skip_last = line[max_index..].len - (11 - buff_ind);
            const til = @min(skip_last, line[max_index..].len);

            // std.debug.print("Searching {s}: skip {}", .{line[max_index..max_index + til], skip_last});
            const new_max_index, const max = find_max(line[max_index..max_index + til]);

            // std.debug.print("\tMax = {c}\n", .{max});

            buff[buff_ind] = max;
            buff_ind += 1;

            max_index += new_max_index + 1;
        }
        
        var print_buff: [12]u8 = undefined;
        const slice = try std.fmt.bufPrint(&print_buff, "{s}", .{buff[0..]});
        // std.debug.print("Found {s}\n", .{slice});
        const jolt = try std.fmt.parseInt(u64, slice, 10);

        // std.debug.print("Max jolt: {}\n", .{jolt});
        count += jolt;
    }
    std.debug.print("Count: {}\n", .{count});
    }

