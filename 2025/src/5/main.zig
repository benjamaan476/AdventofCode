const std = @import("std");

const data = @embedFile("data.txt");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};

    var count: u64 = 0;


    var ranges = std.AutoHashMap(struct {start: u64, end: u64 }, void).init(gpa.allocator());
    defer ranges.deinit();

    var ingredients = std.AutoHashMap(u64, void).init(gpa.allocator());
    defer ingredients.deinit();

    var lines = std.mem.splitScalar(u8, data, '\n');
    lines: while (lines.next()) |l| {
        const line = std.mem.trimEnd(u8, l, "\r");
        // std.debug.print("{s}\n", .{line});
        if(line.len == 0 or std.mem.eql(u8, line, " ")) break;

        var iter = std.mem.tokenizeScalar(u8, line, '-');
        const start = try std.fmt.parseInt(u64, iter.next().?, 10);
        const end = try std.fmt.parseInt(u64, iter.next().?, 10);

        var range_iter = ranges.keyIterator();
        while(range_iter.next()) |range| {
            //Complete overlap
            if (start < range.start and end > range.end) {
                range.start = start;
                range.end = end;
                continue :lines;
            }

            //Overlap at start
            if (start < range.start and end < range.end and end > range.start) {
                range.start = start;
                continue :lines;
            }

            //Overlap at end
            if(start > range.start and start < range.end and end > range.end) {
                range.end = end;
                continue :lines;
            }

        }

        try ranges.put(.{.start = start, .end = end}, {});

    }

           {
               var collapsed = true;
               while(collapsed) {
                   collapsed = false;

                   var range_iterator = ranges.keyIterator();
                   while(range_iterator.next()) |range| {
                       var other_range_iterator  = ranges.keyIterator();
                       while(other_range_iterator.next()) |other_range| {
                           if(range == other_range) continue;
                           //Complete overlap
                           if (other_range.start <= range.start and other_range.end >= range.end) {
                               range.start = other_range.start;
                               range.end = other_range.end;
                               ranges.removeByPtr(other_range);
                               collapsed = true;
                           } else if (other_range.end >= range.start and other_range.start < range.start) {
                               range.start = other_range.start;
                               ranges.removeByPtr(other_range);
                               collapsed = true;
                           } else if (other_range.start >= range.start and other_range.end <= range.end) {
                               ranges.removeByPtr(other_range);
                               collapsed = true;
                           } else if (other_range.start <= range.end and other_range.end >= range.end) {
                               range.end = other_range.end;
                               ranges.removeByPtr(other_range);
                               collapsed = true;
                           }

                       }
                   }
               }
           }

           while(lines.next()) |l| {
               const line = std.mem.trimEnd(u8, l, "\r");
               if(line.len == 0 or std.mem.eql(u8, line, " ")) break;
               try ingredients.put(try std.fmt.parseInt(u64, line, 10), {});
           }

           var iter = ingredients.keyIterator();
           outer: while(iter.next()) |ingredient| {
               var range_iter = ranges.keyIterator();
               while (range_iter.next()) |range| {
                   if(ingredient.* >= range.start and ingredient.* <= range.end) {
                       count += 1;
                       continue :outer;
                   }
               }
           }

                  std.debug.print("Count: {}\n", .{count});

                  var fresh_count: u64 = 0;
                  var range_iter = ranges.keyIterator();
                  while(range_iter.next()) |range| {
                      std.debug.print("{}-{}\n", .{range.start, range.end});
                      fresh_count += range.end + 1 - range.start;
                  }
                  std.debug.print("Fresh: {}\n", .{fresh_count});

}
