const std = @import("std");

pub const DayNumber = 11;

// Automatically embedded at compile time
pub const data = @embedFile("data/day11.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator; // autofix
    var cpu = CPU.init(2026);
    try cpu.proc(input);
    return cpu.acc;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = allocator;
    _ = input;
    return 0;
}

const CPU = struct {
    acc: i64,
    pub fn init(initial_value: i64) CPU {
        return .{
            .acc = initial_value,
        };
    }
    fn number(self: CPU, str: []const u8) !i64 {
        if (std.mem.eql(u8, str, "acc")) return self.acc;
        return std.fmt.parseInt(i64, str, 10) catch |e| {
            std.debug.print("Cant parse '{s}' to int\n", .{str});
            return e;
        };
    }
    pub fn proc(self: *CPU, lines: []const u8) !void {
        var it = std.mem.tokenizeScalar(u8, lines, '\n');
        while (it.next()) |line|
            try self.proc_line(line);
    }
    pub fn proc_line(self: *CPU, line: []const u8) !void {
        var it = std.mem.tokenizeScalar(u8, line, ' ');
        _ = it.next();
        _ = it.next();
        if (std.mem.find(u8, it.rest(), "if ")) |pos| {
            var it2 = std.mem.tokenizeScalar(u8, it.rest()[pos + 3 ..], ' ');
            const a = try self.number(it2.next().?);
            const op = it2.next().?;
            const b = try self.number(it2.next().?);
            if (op[0] == '<') {
                if (a >= b) return;
            } else {
                if (a <= b) return;
            }
        }
        const a = try self.number(it.next().?);
        const op = it.next().?;
        const b = try self.number(it.next().?);
        self.acc = if (op[0] == '+') a + b else a - b;
    }
};

test "part 1" {
    const example =
        \\acc = acc + 48 if acc < 460
        \\acc = 1538 - acc
        \\acc = 2109 - acc if acc > 1055
        \\acc = acc + 513
        \\acc = acc + -8 if acc > 1554
        \\acc = 3937 - acc
        \\acc = 4773 - acc if acc > 2385
        \\acc = acc + 1 if acc > 2380
        \\acc = 4765 - acc if acc < 2382
        \\acc = acc + -1 if acc < 2384
        \\acc = 4769 - acc if acc < 2385
        \\acc = acc + -359
    ;

    const result = try part1(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 3545), result);
}

test "part 2" {
    const example =
        \\example input
    ;

    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 0), result);
}
