const std = @import("std");

const u = @import("util");
const g = u.grid;

pub const DayNumber = 7;

// Automatically embedded at compile time
pub const data = @embedFile("data/day07.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var lines = u.lines(input);
    var prog = std.StringHashMap(Instruction).init(allocator);
    defer prog.deinit();

    while (lines.next()) |line| {
        const inst = try Instruction.parse(allocator, line);
        try prog.put(inst.label, inst);
    }
    const shovel = prog.get("SHOVEL") orelse return error.NoShovelInst;
    const ret = try eval(shovel, prog);
    _ = ret; // autofix
    // std.debug.print("{any}\n", .{ret});
    return 0;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var lines = u.lines(input);
    var prog = std.StringHashMap(Instruction).init(allocator);
    defer prog.deinit();

    while (lines.next()) |line| {
        const inst = try Instruction.parse(allocator, line);
        try prog.put(inst.label, inst);
    }
    const shovel = prog.get("X") orelse return error.NoXInst;
    const ret = try eval(shovel, prog);
    std.debug.print("{any}\n", .{ret});
    return 0;
}

const Point = struct {
    x: i64 = 0,
    y: i64 = 0,
    pub fn parse(str: []const u8) Point {
        const comma = std.mem.findScalarPos(u8, str, 0, ',') orelse unreachable;
        const ret = Point{
            .x = std.fmt.parseInt(i64, str[0..comma], 10) catch unreachable,
            .y = std.fmt.parseInt(i64, str[comma + 1 .. str.len], 10) catch unreachable,
        };

        return ret;
    }
    pub fn add(self: Point, other: Point) Point {
        return .{
            .x = self.x + other.x,
            .y = self.y + other.y,
        };
    }
    pub fn mid(self: Point, other: Point) Point {
        return .{
            .x = @divFloor(self.x + other.x, 2),
            .y = @divFloor(self.y + other.y, 2),
        };
    }
};

fn eval(inst: Instruction, program: std.StringHashMap(Instruction)) !Point {
    const ret: ?Point = blk: switch (inst.position) {
        .absolute => |a| break :blk a,
        .relative => |r| {
            const from = try eval(program.get(r.other) orelse return error.CantFindLabel, program);
            const rel = r.translation;
            return from.add(rel);
        },
        .between => |b| {
            const p1 = try eval(program.get(b.a) orelse return error.CantFindLabel, program);
            const p2 = try eval(program.get(b.b) orelse return error.CantFindLabel, program);
            return p1.mid(p2);
        },
    };
    return ret.?;
}

const Instruction = struct {
    label: []const u8,
    position: union(enum) {
        relative: struct {
            other: []const u8,
            translation: Point,
        },
        between: struct {
            a: []const u8,
            b: []const u8,
        },
        absolute: Point,
    },
    pub fn parse(alloc: std.mem.Allocator, line: []const u8) !Instruction {
        _ = alloc; // autofix
        var inst: Instruction = undefined;
        var iter = std.mem.tokenizeScalar(u8, line, ' ');
        inst.label = iter.next() orelse return error.InvalidInstruction;
        _ = iter.next();
        const pos = iter.next() orelse return error.InvalidInstruction;
        inst.position = blk: {
            if (std.mem.eql(u8, "at", pos)) {
                break :blk .{ .absolute = Point.parse(iter.rest()) };
            } else if (std.mem.eql(u8, "between", pos)) {
                const a = iter.next() orelse unreachable;
                _ = iter.next() orelse unreachable;
                const b = iter.next() orelse unreachable;
                break :blk .{
                    .between = .{ .a = a, .b = b },
                };
            } else {
                const p = Point.parse(pos);
                _ = iter.next() orelse unreachable;
                const l = iter.next() orelse unreachable;
                break :blk .{
                    .relative = .{
                        .translation = p,
                        .other = l,
                    },
                };
            }
        };
        return inst;
    }
};

test "part 1" {
    const example =
        \\A is at 10606,13707
        \\B is +17,-161 from A
        \\C is -91,+60 from D
        \\E is at 10379,13888
        \\G is +0,-0 from H
        \\SHOVEL is between F and C
        \\F is at 9960,13817
        \\D is between E and B
    ;

    const result = try part1(std.testing.allocator, example);
    // std.debug.print("result: {any}\n", .{result});
    try std.testing.expectEqual(0, result);
    // try std.testing.expectEqual(Point{ .x = 10185, .y = 13797 }, result);
}

// test "part 2" {
//     const example =
//         \\example input
//     ;

//     const result = try part2(std.testing.allocator, example);
//     try std.testing.expectEqual(@as(i64, 0), result);
// }
