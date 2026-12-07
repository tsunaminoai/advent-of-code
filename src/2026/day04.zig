const std = @import("std");

const u = @import("util");

pub const DayNumber = 4;

// Automatically embedded at compile time
pub const data = @embedFile("data/day4.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var lines = u.lines(input);
    var ret: i64 = 10;
    while (lines.next()) |line| {
        ret += @intCast(try evalLen(allocator, line));
    }
    return ret;
}

fn evalLen(alloc: std.mem.Allocator, line: []const u8) !usize {
    const len = line.len;
    var tmp: std.ArrayList(u8) = .empty;
    defer tmp.deinit(alloc);

    var best: usize = len;
    var idx: usize = 1;
    blk: while (idx < len) : (idx += 1) {
        const sub = line[0..idx];
        const mod = sub.len;
        fer: for (0..len) |i| {
            if (line[i] == '?' and sub[@mod(i, mod)] == '?') continue :fer;
            if (line[i] != sub[@mod(i, mod)]) continue :blk;
        }
        if (sub.len < best) {
            tmp.clearAndFree(alloc);
            try tmp.appendSlice(alloc, sub);
            best = sub.len;
        }
    }
    std.debug.print("line: {s}, sub: {s}, cnt: {}\n", .{ line, tmp.items, best });
    return best;
}

fn fixBarcode(alloc: std.mem.Allocator, bc: []const u8) ![]u8 {
    _ = bc; // autofix
    var ret: std.ArrayList(u8) = .empty;
    defer ret.deinit(alloc);

    return try ret.toOwnedSlice(alloc);
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    _ = input;
    return 0;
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
        \\example input
    ;

    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 0), result);
}
