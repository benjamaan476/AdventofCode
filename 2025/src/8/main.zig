const std = @import("std");

const data = @embedFile("data.txt");

const Coord = struct {
    x: i64,
    y: i64,
    z: i64,

    fn dist2(self: Coord, other: Coord) i64 {
        return (self.x - other.x) * (self.x - other.x) + (self.y - other.y) * (self.y - other.y) + (self.z - other.z) * (self.z - other.z);
    }

    fn eql(self: Coord, other: Coord) bool {
        return self.x == other.x and self.y == other.y and self.z == other.z;
    }
};

const circuit = std.AutoArrayHashMap(usize, void);

pub fn main() !void {
    var count: u64 = 0;
    
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    var coords = std.AutoHashMap(Coord, bool).init(allocator);
    defer coords.deinit();

    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    while (lines.next()) |l| {
        const line = std.mem.trimEnd(u8, l, "\r");
        var iter = std.mem.tokenizeScalar(u8, line, ',');
        const x = try std.fmt.parseInt(i64, iter.next().?, 10);
        const y = try std.fmt.parseInt(i64, iter.next().?, 10);
        const z = try std.fmt.parseInt(i64, iter.next().?, 10);

        try coords.put(.{.x = x, .y = y, .z = z}, false);
    }

    var circuits: std.ArrayList(circuit) = .empty;

    for(0..10) |_| {
        var idx1: usize = undefined;
        var coord1: Coord = undefined;
        var idx2: usize = undefined;
        var coord2: Coord = undefined;
        var shortest: i64 = std.math.maxInt(i64);

        var coord_iter = coords.keyIterator();
        var i: usize = 0;
        while(coord_iter.next()) |coord| : (i += 1) {
            var other_iter = coords.keyIterator();
            var j: usize = 0;
            while(other_iter.next()) |other| : (j += 1) {
                if(j <= i) continue;

                const distance = coord.dist2(other.*);
                if(distance < shortest) {

                    const found = for(circuits.items) |c| {
                        if(c.contains(i) and c.contains(j)) {
                             break true;
                        }
                    } else false;

                    if(!found) {
                        idx1 = i;
                        coord1 = coord.*;
                        idx2 = j;
                        coord2 = other.*;
                        shortest = distance;
                    }
                }
            }
        }

        if(coords.getPtr(coord1)) |coord| {
            coord.* = true;
        } else continue;
        if(coords.getPtr(coord2)) |coord| {
            coord.* = true;
        } else continue;

        const found = for(circuits.items) |*c| {
            if(c.contains(idx1) and !c.contains(idx2)) {
                try c.put(idx2, {});
                break true;
            } else if (c.contains(idx2) and !c.contains(idx1)) {
                try c.put(idx1, {});
                break true;
            }
        } else false;

        if(!found) {
            try circuits.append(allocator, circuit.init(allocator));
            try circuits.items[circuits.items.len - 1].put(idx1, {});
            try circuits.items[circuits.items.len - 1].put(idx2, {});
        }
    for(circuits.items) |c| {
        std.debug.print("{} ", .{c.count()});
    }
    std.debug.print("\n", .{});
    }
    
    var coord_iter = coords.iterator();
    while(coord_iter.next()) |coord| {
        if(!coord.value_ptr.*) {
            try circuits.append(allocator, circuit.init(allocator));
            try circuits.items[circuits.items.len - 1].put(undefined, {});
        }
    }

    var circuit_lens: std.ArrayList(usize) = .empty;
    for(circuits.items) |c| {
        // std.debug.print("{}\n", .{c.count()});
        try circuit_lens.append(allocator, c.count());
    }

    std.mem.sort(usize, circuit_lens.items, {}, comptime std.sort.desc(usize));
    var accum: u64 = 0;
    for(circuit_lens.items) |c| {
        std.debug.print("{}\n", .{c});
        accum += c;
    }
    
    count = circuit_lens.items[0] * circuit_lens.items[1] * circuit_lens.items[2];

    std.debug.print("Accum: {}\n", .{accum});
    std.debug.print("Count: {}\n", .{count});
}
