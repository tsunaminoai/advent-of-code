const std = @import("std");

pub const DayNumber = 2;

// Automatically embedded at compile time
pub const data = @embedFile("data/day02.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    var tape = Tape{};
    for (input) |char| {
        tape.moveTo(char);
    }
    return @intCast(tape.distance);
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    _ = input;
    return 0;
}

pub const Tape = struct {
    index: u8 = 0,
    distance: usize = 0,

    const colors = "roygbv";

    pub fn move(self: *Tape, inc: u8) void {
        self.distance += 1;
        self.index = @mod(self.index + inc, @as(u8, @intCast(colors.len)));
    }
    pub fn read(self: Tape) u8 {
        return colors[self.index];
    }

    pub fn moveTo(self: *Tape, char: u8) void {
        if (char == '\n') return;
        self.move(1);
        while (self.read() != char)
            self.move(1);
    }
};
test "tape" {
    var t = Tape{};
    t.move(4);
    try std.testing.expectEqual(4, t.index);
    t.move(4);
    try std.testing.expectEqual(2, t.index);
    try std.testing.expectEqual('y', t.read());
}
test "part 1" {
    const example1 = "obbvb";
    const example2 = "roygbv";
    const example3 = "vbgyor";
    const example4 = "vvvvvv";

    try std.testing.expectEqual(@as(i64, 16), try part1(std.testing.allocator, example1));
    try std.testing.expectEqual(@as(i64, 11), try part1(std.testing.allocator, example2));
    try std.testing.expectEqual(@as(i64, 30), try part1(std.testing.allocator, example3));
    try std.testing.expectEqual(@as(i64, 35), try part1(std.testing.allocator, example4));
}

test "part 2" {
    const example =
        \\example input
    ;

    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 0), result);
}
