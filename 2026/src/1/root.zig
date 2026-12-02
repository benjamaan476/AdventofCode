//! By convention, root.zig is the root source file when making a package.
const std = @import("std");

const config = @import("config");
const source = if (config.test_file) @embedFile("test") else @embedFile("source");

pub fn part_1(init: std.process.Init) !u64 {
    var result: u64 = 1;

    var ids: std.AutoArrayHashMapUnmanaged(u64, u64) = .empty;
    defer ids.deinit(init.gpa);

    var line_iter = std.mem.tokenizeScalar(u8, source, '\n');
    while (line_iter.next()) |line| {
        const trimmed_line = std.mem.trim(u8, line, " \r\n");

        const value = try std.fmt.parseInt(u64, trimmed_line, 10);
        const found = try ids.getOrPut(init.gpa, value);
        if (!found.found_existing) {
            found.key_ptr.* = value;
            found.value_ptr.* = 1;
        } else {
            found.value_ptr.* += 1;
        }
    }

    for (0..3) |_| {
        const maxIndex = std.mem.indexOfMax(u64, ids.values());
        const max = ids.keys()[maxIndex];
        result *= max;
        _ = ids.swapRemove(max);
    }
    return result;
}

pub fn part_2(init: std.process.Init) !u64 {
    var result: u64 = 1;

    var ids: std.AutoArrayHashMapUnmanaged(u64, u64) = .empty;
    defer ids.deinit(init.gpa);

    var line_iter = std.mem.tokenizeScalar(u8, source, '\n');
    while (line_iter.next()) |line| {
        const trimmed_line = std.mem.trim(u8, line, " \r\n");

        const value = try std.fmt.parseInt(u64, trimmed_line, 10);
        const found = try ids.getOrPut(init.gpa, value);
        if (!found.found_existing) {
            found.key_ptr.* = value;
            found.value_ptr.* = 1;
        } else {
            found.value_ptr.* += 1;
        }
    }

    for (0..3) |_| {
        const minIndex = std.mem.indexOfMin(u64, ids.values());
        const min = ids.keys()[minIndex];
        result *= min;
        _ = ids.swapRemove(min);
    }

    return result;
}
