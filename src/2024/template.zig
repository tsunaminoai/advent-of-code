const std = @import("std");
const Array = std.ArrayList;
const Allocator = std.mem.Allocator;
const tst = std.testing;
const math = std.math;

const lib = @import("lib");

pub const DayNumber = 0;

pub const Answer1 = 0;
pub const Answer2 = 0;

pub fn part1(in: []const u8) i64 {
    const ret: i64 = 0;
    _ = in;
    return ret;
}
pub fn part2(in: []const u8) i64 {
    const ret: i64 = 0;
    _ = in;
    return ret;
}
const test_input =
    \\
;

test {
    try std.testing.expectEqual(0, part1(std.testing.allocator, test_input));
    try std.testing.expectEqual(0, part2(std.testing.allocator, test_input));
}
