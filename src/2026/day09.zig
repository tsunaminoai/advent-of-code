const std = @import("std");

const u = @import("util");
const g = u.grid;

pub const DayNumber = 9;

// Automatically embedded at compile time
pub const data = @embedFile("data/day09.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var grid = try g.Grid(u8).initFromString(allocator, input);

    defer grid.deinit();
    fix(&grid);

    std.debug.print("{f}\n", .{grid});
    return 0;
}

fn fix(grid: *g.Grid(u8)) void {
    var iter = grid.cells.iterator();
    var i: usize = 0;
    while (iter.next()) |*cell| {
        switch (cell.value_ptr.contents) {
            '.' => {
                if (cell.value_ptr.pos.x == 0 and cell.value_ptr.pos.y == 0) {
                    cell.value_ptr.contents = 'F';
                }
            },
            '#' => {},
            '|' => {},
            '-' => {},
            'F' => {},
            '7' => {},
            'L' => {},
            'J' => {},
            else => |s| {
                std.debug.print("'{c}' unhandled\n", .{s});
                unreachable;
            },
        }
        i += 1;
    }
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    _ = input;
    return 0;
}

const Tile = enum(u8) {
    obstruction = '#',
    damaged = '.',
    vert = '|',
    horiz = '-',
    corner_tl = 'F',
    corner_tr = '7',
    corner_bl = 'L',
    corner_br = 'J',
};
const Example = struct { []const u8, i64 };
const mid =
    \\...#..
    \\......
    \\F...F.
    \\L..7..
    \\......
    \\...#..
;
const tiny =
    \\F-7
    \\|#|
    \\L-J
;
const big =
    \\..........
    \\.|.F..|...
    \\..|....-..
    \\...L.F-..J
    \\L...#...-.
    \\.....-...|
    \\..7#L..|..
    \\|.........
    \\..||..-.-.
    \\..........
;
test "part 1" {
    const examples: []const Example = &.{
        .{ mid, 290521 },
        .{ tiny, 50104 },
        .{ big, 1853455 },
    };
    _ = examples; // autofix
    // for (examples) |ex| {
    //     const ret = try part1(std.testing.allocator, ex[0]);
    //     std.testing.expectEqual(ex[1], ret) catch |e| {
    //         if (e == error.TestExpectedEqual) {
    //             std.debug.print(
    //                 "Test Failed: \n{s}\n\n",
    //                 .{ex[0]},
    //             );
    //         }
    //         return e;
    //     };
    // }
}

test "part 2" {
    const example =
        \\example input
    ;

    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 0), result);
}
