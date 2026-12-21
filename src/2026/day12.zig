const std = @import("std");

pub const DayNumber = 12;

// Automatically embedded at compile time
pub const data = @embedFile("data/day12.txt");

const live_size = 19;
const example_size = 5;

pub fn part1(gpa: std.mem.Allocator, input: []const u8) !i64 {
    return solve(live_size, gpa, input);
}

pub fn part2(gpa: std.mem.Allocator, input: []const u8) !i64 {
    _ = gpa;
    _ = input;
    return 0;
}

fn RoomMap(comptime N: usize) type {
    return std.AutoHashMapUnmanaged(u8, Room(N));
}

fn loadRooms(comptime N: usize, gpa: std.mem.Allocator, input: []const u8) !RoomMap(N) {
    var rooms: RoomMap(N) = .empty;
    errdefer rooms.deinit(gpa);

    var it = std.mem.splitSequence(u8, input, "\n\n\n");
    while (it.next()) |chunk| {
        if (std.mem.trim(u8, chunk, " \r\n").len == 0) continue;
        const r = try Room(N).parse(chunk);
        try rooms.put(gpa, r.name, r);
    }
    return rooms;
}

fn solve(comptime N: usize, gpa: std.mem.Allocator, input: []const u8) !i64 {
    var rooms = try loadRooms(N, gpa, input);
    defer rooms.deinit(gpa);

    var it = rooms.iterator();
    while (it.next()) |entry| {
        std.debug.print("{f}\n", .{entry.value_ptr.*});
    }

    // TODO: per-(room, level) summary cache + shortest path
    return 0;
}

fn Room(comptime N: usize) type {
    return struct {
        const Self = @This();
        pub const Grid = [N][N]u8;
        pub const Walls = std.bit_set.Integer(N * N);

        name: u8,
        recursive: Grid, // child room names
        walls: Walls, // set bit = wall

        pub inline fn idx(x: usize, y: usize) usize {
            return y * N + x;
        }

        pub fn isWall(self: Self, x: usize, y: usize) bool {
            return self.walls.isSet(idx(x, y));
        }

        pub fn parse(chunk: []const u8) !Self {
            var lines = std.mem.splitScalar(u8, std.mem.trim(u8, chunk, "\r\n"), '\n');

            const header = lines.next() orelse return error.BadRoom;
            const q = std.mem.findScalar(u8, header, '"') orelse return error.BadRoom;
            if (q + 1 >= header.len) return error.BadRoom;

            var room: Self = .{
                .name = header[q + 1],
                .recursive = undefined,
                .walls = .empty,
            };

            var section: u2 = 0; // 0 = recursive names, 1 = walls
            var row: usize = 0;
            while (lines.next()) |raw| {
                const line = std.mem.trimEnd(u8, raw, "\r");
                if (line.len == 0) {
                    if (row == N and section == 0) {
                        section = 1;
                        row = 0;
                    }
                    continue;
                }
                if (line.len != N or row >= N) return error.BadRoom;
                for (line, 0..) |c, x| switch (section) {
                    0 => room.recursive[row][x] = c,
                    else => if (c == '#') room.walls.set(idx(x, row)),
                };
                row += 1;
            }
            if (section != 1 or row != N) return error.BadRoom;
            return room;
        }

        pub fn format(self: Self, w: *std.Io.Writer) std.Io.Writer.Error!void {
            try w.print("Room \"{c}\"\n", .{self.name});
            for (self.recursive) |row| try w.print("{s}\n", .{row[0..]});
            try w.writeByte('\n');
            for (0..N) |y| {
                for (0..N) |x| try w.writeByte(if (self.isWall(x, y)) '#' else '.');
                try w.writeByte('\n');
            }
        }
    };
}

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

test "parse example rooms" {
    var rooms = try loadRooms(example_size, std.testing.allocator, example);
    defer rooms.deinit(std.testing.allocator);

    try std.testing.expectEqual(@as(u32, 4), rooms.count());
    const t = rooms.get('T').?;
    try std.testing.expectEqual(@as(u8, '9'), t.recursive[0][0]);
    try std.testing.expect(t.isWall(0, 0));
    try std.testing.expect(!t.isWall(2, 0));
}

test "room round trip" {
    var rooms = try loadRooms(example_size, std.testing.allocator, example);
    defer rooms.deinit(std.testing.allocator);

    const r = rooms.get('T').?;
    var buf: [128]u8 = undefined;
    var w: std.Io.Writer = .fixed(&buf);
    try w.print("{f}", .{r});
    const r2 = try Room(example_size).parse(w.buffered());
    try std.testing.expectEqualDeep(r, r2);
}

test "part 1 example" {
    // enable once solve() is implemented
    if (true) return error.SkipZigTest;
    const result = try solve(example_size, std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 19472200), result);
}

test "part 2" {
    const result = try part2(std.testing.allocator, "");
    try std.testing.expectEqual(@as(i64, 0), result);
}
