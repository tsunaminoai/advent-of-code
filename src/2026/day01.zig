const std = @import("std");

const u = @import("util");

pub const DayNumber = 1;

// Automatically embedded at compile time
pub const data = @embedFile("data/day01.txt");

const Bins = std.AutoHashMap(i64, i64);
const Bin = struct {
    key: i64,
    count: i64,
};

fn getBins(alloc: std.mem.Allocator, ints: []const i64) ![]Bin {
    var bins: Bins = .init(alloc);
    defer bins.deinit();
    var entries: std.ArrayList(Bin) = .empty;
    defer entries.deinit(alloc);

    for (ints) |int| {
        const bin = try bins.getOrPut(int);
        if (!bin.found_existing)
            bin.value_ptr.* = 0;

        bin.value_ptr.* += 1;
    }

    var it = bins.iterator();
    while (it.next()) |bin| {
        try entries.append(alloc, .{
            .key = bin.key_ptr.*,
            .count = bin.value_ptr.*,
        });
    }
    std.mem.sort(Bin, entries.items, {}, struct {
        fn f(_: void, a: Bin, b: Bin) bool {
            return a.count < b.count;
        }
    }.f);

    return try entries.toOwnedSlice(alloc);
}

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    const list = try u.parseInts(i64, allocator, input);
    defer allocator.free(list);
    const bins = try getBins(allocator, list);
    defer allocator.free(bins);

    var ret: i64 = 1;
    const len = bins.len - 1;
    for (0..3) |i|
        ret *= bins[len - i].key;

    return ret;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    const list = try u.parseInts(i64, allocator, input);
    defer allocator.free(list);
    const bins = try getBins(allocator, list);
    defer allocator.free(bins);

    var ret: i64 = 1;
    for (0..3) |i|
        ret *= bins[i].key;

    return ret;
}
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
test "part 1" {
    const result = try part1(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 186276), result);
}

test "part 2" {
    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 193050), result);
}
