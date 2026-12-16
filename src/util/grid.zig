const std = @import("std");
const Array = std.ArrayList;
const Allocator = std.mem.Allocator;
const tst = std.testing;
const math = std.math;

pub const Error = error{} || std.mem.Allocator.Error;

pub const Position = struct {
    x: usize = 0,
    y: usize = 0,
    pub fn init(x: anytype, y: anytype) Position {
        return .{ .x = @intCast(x), .y = @intCast(y) };
    }
    pub fn add(self: Position, other: Position) Position {
        return .{ .x = self.x + other.x, .y = self.y + other.y };
    }
    pub fn scale(self: Position, scalar: anytype) Position {
        return .{
            .x = self.x * @as(i32, @intCast(scalar)),
            .y = self.y * @as(i32, @intCast(scalar)),
        };
    }
};
test {
    const p1 = Position.init(1, 1);
    const p2 = p1.scale(4);
    const p3 = p2.add(Position.init(-2, 3));
    try tst.expectEqualDeep(Position.init(2, 7), p3);
}

pub fn Cell(comptime T: type) type {
    return struct {
        pos: Position = .{},
        contents: T,
    };
}

pub fn Grid(comptime T: type) type {
    return struct {
        cells: std.AutoHashMap(Position, Cell(T)),
        height: usize = 0,
        width: usize = 0,

        const G = @This();
        pub fn init(alloc: Allocator) G {
            return .{
                .cells = .init(alloc),
            };
        }
        pub fn initFromString(alloc: Allocator, str: []const u8) !G {
            var g = G.init(alloc);
            errdefer g.deinit();
            g.height = std.mem.count(u8, str, "\n") + 1;
            g.width = (std.mem.indexOfScalar(u8, str, '\n') orelse unreachable) + 1;
            var nl: usize = 0;
            for (str, 0..) |ch, i| {
                if (ch == '\n') {
                    nl += 1;
                    continue;
                }
                const pos = Position.init(@mod(i - nl, g.width), @divFloor(i - nl, g.width));
                try g.put(.{ .contents = ch, .pos = pos });
            }
            return g;
        }
        pub fn deinit(self: *G) void {
            self.cells.deinit();
        }
        pub fn isInBounds(self: G, pos: Position) bool {
            return pos.x >= 0 and pos.y >= 0 and pos.x < self.width and pos.y < self.height;
        }
        pub fn put(self: *G, c: Cell(T)) !void {
            if (self.isInBounds(c.pos)) {
                try self.cells.put(c.pos, c);
            }
        }
        pub fn get(self: G, pos: Position) ?Cell(T) {
            if (self.isInBounds(pos)) {
                return self.cells.get(pos);
            }
            return null;
        }
        pub fn format(self: G, writer: *std.Io.Writer) !void {
            var it = self.cells.iterator();
            var i: usize = 0;
            while (it.next()) |ch| {
                if (@mod(i, self.width) == 0) try writer.writeAll("\n");
                try writer.print("{c}", .{ch.value_ptr.contents});
                i += 1;
            }
        }
    };
}
test {
    var g = Grid(u8).init(tst.allocator);
    defer g.deinit();

    g.height = 10;
    g.width = 10;

    try g.put(.{ .contents = 'H', .pos = Position.init(0, 0) });
    try tst.expectEqual(1, g.cells.values().len);
    try tst.expectEqual('H', g.cells.get(Position.init(0, 0)).?.contents);
}
