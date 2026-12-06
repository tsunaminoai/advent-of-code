const std = @import("std");

pub const DayNumber = DAYNUMBER;

// Automatically embedded at compile time
pub const data = @embedFile("data/dayDAYNUMBER.txt");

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
        \\example input
    ;

    const result = try part1(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 0), result);
}

test "part 2" {
    const example =
        \\example input
    ;

    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 0), result);
}
