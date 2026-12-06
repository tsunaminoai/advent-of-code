const std = @import("std");

const u = @import("util");

pub const DayNumber = 3;

// Automatically embedded at compile time
pub const data = @embedFile("data/day03.txt");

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
    const Example = struct { []const u8, i64 };
    const examples: []const Example = &.{
        .{
            \\#...#
            \\.....
            \\.....
            \\.....
            \\#...#
            ,
            1,
        },
        .{
            \\ .#..#
            \\ .....
            \\ .....
            \\ .#..#
            \\ .....
            ,
            1,
        },
        .{
            \\ .....
            \\ .....
            \\ .##..
            \\ .##..
            \\ .....
            ,
            1,
        },
        .{
            \\ #.###
            \\ .##.#
            \\ ##.##
            \\ .#.#.
            \\ .##.#
            ,
            1,
        },
        .{
            \\ #..#
            \\ .##.
            \\ .##.
            \\ #..#
            ,
            2,
        },
        .{
            \\ #...#
            \\ .....
            \\ ..#.#
            \\ .....
            \\ #.#.#
            ,
            2,
        },
        .{
            \\ #...#..
            \\ .......
            \\ ..#...#
            \\ .......
            \\ #...#..
            \\ .......
            \\ ..#...#
            ,
            2,
        },
        .{
            \\ .##..
            \\ .##.#
            \\ .....
            \\ #.##.
            \\ ..##.
            ,
            2,
        },
        .{
            \\#.#.#
            \\.....
            \\#.#.#
            \\.....
            \\#.#.#
            ,
            5,
        },
        .{
            \\#####
            \\#####
            \\#####
            \\#####
            \\#####
            ,
            30,
        },
    };
    var fail = false;
    for (examples) |ex| {
        const ret = try part1(std.testing.allocator, ex[0]);
        std.testing.expectEqual(ex[1], ret) catch |e| {
            if (e == error.TestExpectedEqual) {
                std.debug.print(
                    "Test Failed: \n{s}\n\n",
                    .{ex[0]},
                );
                fail = true;
            } else return e;
        };
    }
    if (fail) return error.TestExpectedEqual;
}

test "part 2" {
    const example =
        \\example input
    ;

    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 0), result);
}
