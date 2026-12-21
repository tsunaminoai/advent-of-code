const std = @import("std");

const g = @import("util").grid;

pub const DayNumber = 12;

// Automatically embedded at compile time
pub const data = @embedFile("data/day12.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var rooms: std.AutoHashMap(u8, Room) = .init(allocator);
    defer rooms.deinit();
    var it = std.mem.splitSequence(u8, input, "\n\n\n");
    while (it.next()) |n| {
        const r = Room.init(n);
        try rooms.put(r.name, r);
        std.debug.print("{f}\n", .{r});
    }
    return 0;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    _ = input;
    return 0;
}

const Room = struct {
    name: u8,
    recursive: []const u8,
    mundane: []const u8,

    pub fn init(str: []const u8) Room {
        const n = str[6];
        const brk = std.mem.findLast(
            u8,
            str,
            "\n\n",
        ) orelse unreachable;
        return .{
            .name = n,
            .recursive = str[11..brk],
            .mundane = str[brk + 3 ..],
        };
    }
    pub fn format(self: Room, writer: *std.Io.Writer) !void {
        try writer.print(
            "Room {c}\nRec\n{s}\n\nMun\n{s}\n----\n",
            .{ self.name, self.recursive, self.mundane },
        );
    }
};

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
