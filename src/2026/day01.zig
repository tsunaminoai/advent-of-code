const std = @import("std");

const u = @import("util");

pub const DayNumber = 1;

// Automatically embedded at compile time
pub const data = @embedFile("data/day01.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var bins: std.AutoHashMap(i64, i64) = .init(allocator);
    const E = @TypeOf(bins).Entry;
    defer bins.deinit();
    const list = try u.parseInts(i64, allocator, input);
    defer allocator.free(list);
    var entries: std.ArrayList(E) = .empty;
    defer entries.deinit(allocator);

    for (list) |int| {
        const bin = try bins.getOrPut(int);
        if (!bin.found_existing)
            bin.value_ptr.* = 0;

        bin.value_ptr.* += 1;
    }

    var it = bins.iterator();
    while (it.next()) |bin| {
        try entries.append(allocator, bin);
    }
    std.mem.sort(@TypeOf(bins).Entry, entries.items, {}, struct {
        fn f(_: void, a: E, b: E) bool {
            return a.value_ptr.* < b.value_ptr.*;
        }
    }.f);

    var ret: i64 = 1;
    const len = entries.items.len - 1;
    for (0..3) |i|
        ret *= entries.items[len - i].key_ptr.*;

    return ret;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    _ = input;
    return 0;
}

test "part 1" {
    const example =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;

    const result = try part1(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 186276), result);
}

test "part 2" {
    const example =
        \\example input
    ;

    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 0), result);
}
