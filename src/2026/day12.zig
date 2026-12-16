const std = @import("std");

pub const DayNumber = 12;

// Automatically embedded at compile time
pub const data = @embedFile("data/day12.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    _ = input;
    return 0;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    _ = input;
    return 0;
}

test "part 1" {
    const example =
        \\Room "T":
        \\
        \\92tt9
        \\2929t
        \\TTt2T
        \\ttt29
        \\99t9t
        \\
        \\##.##
        \\##..#
        \\..#..
        \\#...#
        \\##.##
        \\
        \\
        \\Room "t":
        \\
        \\t9tt9
        \\9t2tt
        \\t9t9t
        \\tt22t
        \\9tt29
        \\
        \\##.##
        \\##..#
        \\..#..
        \\#..##
        \\##.##
        \\
        \\
        \\Room "9":
        \\
        \\92229
        \\ttt9t
        \\t2ttt
        \\t9t29
        \\9tt9t
        \\
        \\##.##
        \\###.#
        \\..#..
        \\#.###
        \\##.##
        \\
        \\
        \\Room "2":
        \\
        \\92299
        \\222t2
        \\222t2
        \\9t222
        \\29229
        \\
        \\##.##
        \\#..##
        \\..#..
        \\##..#
        \\##.##
    ;

    const result = try part1(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 19472200), result);
}

test "part 2" {
    const example =
        \\example input
    ;

    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 0), result);
}
