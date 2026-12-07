const std = @import("std");

const u = @import("util");

pub const DayNumber = 3;

// Automatically embedded at compile time
pub const data = @embedFile("data/day03.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var g = u.grid.Grid(u8).init(allocator);
    defer g.deinit();
    g.height = std.mem.count(u8, input, "\n") + 1;
    g.width = (std.mem.indexOfScalar(u8, input, '\n') orelse unreachable) + 1;
    for (input, 0..) |ch, i| {
        const pos = u.grid.Position.init(@mod(i, g.width), @divFloor(i, g.width));
        try g.put(.{ .contents = ch, .pos = pos });
    }
    var squares: i64 = 0;
    for (0..g.height) |y| {
        for (0..g.width) |x| {
            const top_left = g.get(.{ .x = x, .y = y }) orelse continue;
            if (top_left.contents != '#') continue;
            const max_side = @min(g.width - x, g.height - y) - 1;
            for (1..max_side + 1) |s| {
                const top_right = g.get(.{ .x = x + s, .y = y }) orelse continue;
                if (top_right.contents != '#') continue;
                const bottom_left = g.get(.{ .x = x, .y = y + s }) orelse continue;
                if (bottom_left.contents != '#') continue;
                const bottom_right = g.get(.{ .x = x + s, .y = y + s }) orelse continue;
                if (bottom_right.contents == '#') squares += 1;
            }
        }
    }
    return squares;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    _ = input;
    return 0;
}

const Example = struct { []const u8, i64 };
test "part 1" {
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
            \\.#..#
            \\.....
            \\.....
            \\.#..#
            \\.....
            ,
            1,
        },
        .{
            \\.....
            \\.....
            \\.##..
            \\.##..
            \\.....
            ,
            1,
        },
        .{
            \\#.###
            \\.##.#
            \\##.##
            \\.#.#.
            \\.##.#
            ,
            1,
        },
        .{
            \\#..#
            \\.##.
            \\.##.
            \\#..#
            ,
            2,
        },
        .{
            \\#...#
            \\.....
            \\..#.#
            \\.....
            \\#.#.#
            ,
            2,
        },
        .{
            \\#...#..
            \\.......
            \\..#...#
            \\.......
            \\#...#..
            \\.......
            \\..#...#
            ,
            2,
        },
        .{
            \\.##..
            \\.##.#
            \\.....
            \\#.##.
            \\..##.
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
            \\.#...
            \\....#
            \\.....
            \\#....
            \\...#.
            ,
            1,
        },
        .{
            \\..#..
            \\.....
            \\#...#
            \\.....
            \\..#..
            ,
            1,
        },
        .{
            \\....#..
            \\.......
            \\#......
            \\.......
            \\......#
            \\.......
            \\..#....
            ,
            1,
        },
        .{
            \\#..#..#
            \\.......
            \\.......
            \\#..#..#
            \\.......
            \\.......
            \\#..#..#
            ,
            6,
        },
        .{
            \\..#....
            \\....#..
            \\.#....#
            \\...#...
            \\#....#.
            \\..#....
            \\....#..
            ,
            6,
        },
        .{
            \\#.###
            \\.##.#
            \\##.##
            \\.#.#.
            \\.##.#
            ,
            5,
        },
        .{
            \\#######
            \\#######
            \\#######
            \\#######
            \\#######
            \\#######
            \\#######
            ,
            196,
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
