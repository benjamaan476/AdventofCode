const std = @import("std");

pub const PatternType = enum { digit, word, character, positive_group, negative_group, start_anchor, end_anchor, one_or_more, zero_or_once, zero_or_more, wild, alternation, backreference };

pub const RepeatType = enum { exact, top_bounded, lower_bounded, bounded };

pub const PatternToken = struct {
    type: PatternType = undefined,
    data: ?std.ArrayList(u8) = null,
    modifier: ?PatternType = null,
    allocator: std.mem.Allocator = undefined,
    sub_pattern: ?std.ArrayList(std.ArrayList(PatternToken)) = null,
    repeat: struct {
        type: RepeatType,
        amount: i8 = 0,
        bottom: u8 = 0,
        upper: u8 = 0,
    } = undefined,

    pub fn init(comptime token_type: PatternType) PatternToken {
        return .{ .type = token_type };
    }

    pub fn initWithData(token_type: PatternType, dat: []const u8, allocator: std.mem.Allocator) !PatternToken {
        var data = try std.ArrayList(u8).initCapacity(allocator, dat.len);
        try data.appendSlice(allocator, dat);
        return .{ .type = token_type, .data = data, .allocator = allocator };
    }

    pub fn initWithSubPattern(token_type: PatternType, sub_patterns: std.ArrayList(std.ArrayList(PatternToken)), allocator: std.mem.Allocator) !PatternToken {
        return .{ .type = token_type, .sub_pattern = sub_patterns, .allocator = allocator };
    }

    pub fn deinit(self: *PatternToken) void {
        if (self.data != null) {
            self.data.?.deinit(self.allocator);
        }
        if (self.sub_pattern != null) {
            for (self.sub_pattern.?.items) |*token| {
                for (token.*.items) |*tk| {
                    tk.deinit();
                }
                token.deinit(self.allocator);
            }
            self.sub_pattern.?.deinit(self.allocator);
        }
    }

    pub fn is_greedy(self: PatternToken) bool {
        var greedy: bool = false;
        if (self.sub_pattern != null) {
            outer: for (self.sub_pattern.?.items) |sp| {
                for (sp.items) |s| {
                    if (s.is_greedy()) {
                        greedy = true;
                        break :outer;
                    }
                }
            }
        }

        return greedy or self.modifier == .one_or_more or self.modifier == .zero_or_once or self.modifier == .zero_or_more;
    }

    pub fn print(self: PatternToken) void {
        std.debug.print("Type: {}", .{self.type});
        defer std.debug.print("\n", .{});
        if (self.data != null) {
            std.debug.print(", data: {s}", .{self.data.?.items});
        }
        if (self.modifier) |mod| {
            std.debug.print(", modifier: {}", .{mod});
        }
    }

    fn calculatePatternSize(pattern: []const u8) usize {
        var size: usize = 0;
        for (pattern[0..]) |char| {
            if (switch (char) {
                '\\' => true,
                '[' => true,
                '^' => true,
                ']' => true,
                else => false,
            }) {
                continue;
            }
            size += 1;
        }
        if (pattern[0] == '^') {
            size += 1;
        }
        return size;
    }

    pub fn tokenizePattern(pattern: []const u8, allocator: std.mem.Allocator) !std.ArrayList(PatternToken) {
        var tokens = try std.ArrayList(PatternToken).initCapacity(allocator, calculatePatternSize(pattern));
        var escaped: bool = false;
        var advance: usize = 0;
        for (pattern[0..], 0..) |char, i| {
            if (advance > 0) {
                advance -= 1;
                continue;
            }
            if (escaped) {
                //Match digit
                const token = ret: switch (char) {
                    'd' => PatternToken.init(.digit),
                    'w' => PatternToken.init(.word),
                    '\\' => {
                        break :ret try PatternToken.initWithData(.character, "\\", allocator);
                    },
                    '0'...'9' => {
                        const next = &[_]u8{char};
                        if (std.mem.indexOfAny(u8, next, "1234567890") != null) {
                            break :ret try PatternToken.initWithData(.backreference, next, allocator);
                        } else unreachable();
                    },
                    else => unreachable("Unrecognised escape in pattern"),
                };

                if (char == '\\') {
                    advance = 1;
                }

                tokens.appendAssumeCapacity(token);
                escaped = false;
                continue;
            }
            switch (char) {
                '\\' => {
                    escaped = true;
                    continue;
                },
                '[' => {
                    if (i + 1 >= pattern.len) {
                        unreachable("Malformed pattern");
                    }
                    const skip: u8, const token_type: PatternType = if (pattern[i + 1] == '^')
                        .{ 2, .negative_group }
                    else
                        .{ 1, .positive_group };

                    const take = std.mem.indexOfAny(u8, pattern[i + skip ..], "]").?;
                    const token = try PatternToken.initWithData(token_type, pattern[i + skip .. i + take + skip], allocator);
                    tokens.appendAssumeCapacity(token);
                    advance = take + skip;
                    continue;
                },
                '(' => {
                    var group_count: u8 = 1;
                    var ii: u8 = 0;
                    while (i + 1 + ii < pattern.len) : (ii += 1) {
                        if (pattern[i + 1 + ii] == '(') {
                            group_count += 1;
                        }
                        if (pattern[i + 1 + ii] == ')') {
                            group_count -= 1;
                            if (group_count == 0) {
                                break;
                            }
                        }
                    }
                    const take = ii;
                    // std.debug.print("Group found {s}\n", .{pattern[i + 1 .. i + 1 + take]});

                    // const take = std.mem.indexOfAny(u8, pattern[i + 1 ..], ")").?;

                    var alternative_tokens = std.mem.tokenizeScalar(u8, pattern[i + 1 .. i + 1 + take], '|');
                    var sub_patterns = try std.ArrayList(std.ArrayList(PatternToken)).initCapacity(allocator, alternative_tokens.buffer.len);
                    while (alternative_tokens.next()) |alt| {
                        // std.debug.print("{s}\n", .{alt});
                        const sub_pattern = try PatternToken.tokenizePattern(alt, allocator);
                        try sub_patterns.append(allocator, sub_pattern);
                    }
                    const token = try PatternToken.initWithSubPattern(.alternation, sub_patterns, allocator);
                    tokens.appendAssumeCapacity(token);
                    advance = take + 1;
                    continue;
                },
                '{' => {
                    const take = std.mem.indexOfAny(u8, pattern[i + 1 ..], "}").?;
                    var repeat_pattern = std.mem.splitScalar(u8, pattern[i + 1 .. i + 1 + take], ',');
                    //Exact
                    if (repeat_pattern.buffer.len == 1) {
                        tokens.items[tokens.items.len - 1].repeat = .{ .amount = try std.fmt.parseInt(i8, repeat_pattern.first(), 10), .type = .exact };
                    } else {
                        const first = std.fmt.parseInt(i8, &[_]u8{repeat_pattern.buffer[0]}, 10) catch null;
                        const second = std.fmt.parseInt(i8, &[_]u8{repeat_pattern.buffer[1]}, 10) catch null;
                        if (first != null and second == null) {
                            tokens.items[tokens.items.len - 1].repeat = .{ .type = .lower_bounded, .amount = first.? };
                        }
                    }
                    advance = take + 1;
                    continue;
                },
                '^' => {
                    const token = PatternToken.init(.start_anchor);
                    tokens.appendAssumeCapacity(token);
                    continue;
                },
                '$' => {
                    const token = PatternToken.init(.end_anchor);
                    tokens.appendAssumeCapacity(token);
                    continue;
                },
                '.' => {
                    const token = PatternToken.init(.wild);
                    tokens.appendAssumeCapacity(token);
                    continue;
                },
                '+' => {
                    tokens.items[tokens.items.len - 1].modifier = .one_or_more;
                    continue;
                },
                '?' => {
                    tokens.items[tokens.items.len - 1].modifier = .zero_or_once;
                },
                '*' => {
                    tokens.items[tokens.items.len - 1].modifier = .zero_or_more;
                },
                else => {
                    // std.debug.print("{c}\n", .{char});
                    const arr: [1]u8 = [1]u8{char};
                    // const last = tokens.getLastOrNull();
                    // if (last != null and last.?.type == .character and last.?.modifier == .one_or_more and last.?.data.?.getLast() == char) {
                    //     //Skip greedy
                    //     continue;
                    // }
                    const token = try PatternToken.initWithData(.character, &arr, allocator);
                    tokens.appendAssumeCapacity(token);
                    continue;
                },
            }
        }

        return tokens;
    }
};
