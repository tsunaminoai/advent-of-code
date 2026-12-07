const std = @import("std");

const u = @import("util");

pub const DayNumber = 4;

// Automatically embedded at compile time
pub const data = @embedFile("data/day04.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator; // autofix
    var lines = u.lines(input);
    var ret: i64 = 0;
    while (lines.next()) |line| {
        ret += @intCast(minCycle(line));
    }
    return ret;
}

fn minCycle(line: []const u8) usize {
    var len: usize = 1;
    while (len < line.len) : (len += 1) {
        if (cycleWorks(line, len)) return len;
    }
    return line.len;
}
fn cycleWorks(line: []const u8, len: usize) bool {
    for (0..len) |i| {
        var color: u8 = '?';
        var j = i;
        while (j < line.len) : (j += len) {
            const c = line[j];
            if (c == '?') continue;
            if (color == '?') color = c else if (color != c) return false;
        }
    }
    return true;
}

fn fixBarcode(alloc: std.mem.Allocator, bc: []const u8) ![]u8 {
    _ = bc; // autofix
    var ret: std.ArrayList(u8) = .empty;
    defer ret.deinit(alloc);

    return try ret.toOwnedSlice(alloc);
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var complete: std.ArrayList(u8) = .empty;
    defer complete.deinit(allocator);

    var lines = u.lines(input);

    while (lines.next()) |line| try complete.appendSlice(allocator, line);
    return @intCast(minCycle(complete.items));
}

test "part 1" {
    const example =
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
    ;
    const result = try part1(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 16), result);
}

test "part 2" {
    const example =
        \\rro??
        \\?g
        \\?g???
        \\??r?????
        \\??g?
        \\??
        \\yy?v?o
        \\???v
        \\b?g??
        \\?y??v?or
        \\????r?o
        \\??
        \\?????
        \\?r??v?r
    ;
    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 16), result);
}
