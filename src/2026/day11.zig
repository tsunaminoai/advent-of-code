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

const Range = struct { lo: i64, hi: i64 };

const Instr = struct {
    flip: bool, // acc = x - acc
    x: i64,
    cond: u8, // '<', '>' or 0
    y: i64,
};

fn parseLine(line: []const u8) !?Instr {
    if (line.len <= 1) return null;
    var it = std.mem.tokenizeScalar(u8, line, ' ');
    _ = it.next();
    _ = it.next();
    const a = it.next().?;
    _ = it.next();
    const b = it.next().?;
    var ins: Instr = .{ .flip = false, .x = 0, .cond = 0, .y = 0 };
    if (std.mem.eql(u8, a, "acc")) {
        ins.x = try std.fmt.parseInt(i64, b, 10);
    } else {
        ins.flip = true;
        ins.x = try std.fmt.parseInt(i64, a, 10);
    }
    if (it.next() != null) {
        _ = it.next();
        ins.cond = it.next().?[0];
        ins.y = try std.fmt.parseInt(i64, it.next().?, 10);
    }
    return ins;
}

// Undo one instruction: every range of acc that could have led to 'ranges'
fn undo(allocator: std.mem.Allocator, ins: Instr, ranges: []const Range) !std.ArrayList(Range) {
    var out: std.ArrayList(Range) = .empty;
    // values where the instruction ran and where it was skipped
    var run: Range = .{ .lo = std.math.minInt(i64), .hi = std.math.maxInt(i64) };
    var skip: Range = .{ .lo = 1, .hi = 0 }; // empty
    if (ins.cond == '<') {
        run.hi = ins.y - 1;
        skip = .{ .lo = ins.y, .hi = std.math.maxInt(i64) };
    } else if (ins.cond == '>') {
        run.lo = ins.y + 1;
        skip = .{ .lo = std.math.minInt(i64), .hi = ins.y };
    }
    for (ranges) |r| {
        // ran: find the old acc that made this range
        const before: Range = if (ins.flip)
            .{ .lo = ins.x - r.hi, .hi = ins.x - r.lo }
        else
            .{ .lo = r.lo - ins.x, .hi = r.hi - ins.x };
        const ran: Range = .{ .lo = @max(before.lo, run.lo), .hi = @min(before.hi, run.hi) };
        if (ran.lo <= ran.hi) try out.append(allocator, ran);
        // skipped: acc didn't change
        const kept: Range = .{ .lo = @max(r.lo, skip.lo), .hi = @min(r.hi, skip.hi) };
        if (kept.lo <= kept.hi) try out.append(allocator, kept);
    }
    return out;
}

fn lessThan(_: void, a: Range, b: Range) bool {
    return a.lo < b.lo;
}

// Sort and join ranges that overlap or touch so the list stays small
fn merge(ranges: *std.ArrayList(Range)) void {
    std.mem.sort(Range, ranges.items, {}, lessThan);
    var n: usize = 0;
    for (ranges.items) |r| {
        if (n > 0 and r.lo <= ranges.items[n - 1].hi + 1) {
            ranges.items[n - 1].hi = @max(ranges.items[n - 1].hi, r.hi);
        } else {
            ranges.items[n] = r;
            n += 1;
        }
    }
    ranges.shrinkRetainingCapacity(n);
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var prog: std.ArrayList(Instr) = .empty;
    defer prog.deinit(allocator);
    var it = std.mem.tokenizeScalar(u8, input, '\n');
    while (it.next()) |line|
        if (try parseLine(line)) |ins| try prog.append(allocator, ins);

    var ranges: std.ArrayList(Range) = .empty;
    try ranges.append(allocator, .{ .lo = 2026, .hi = 2026 });
    var i = prog.items.len;
    while (i > 0) : (i -= 1) {
        var next = try undo(allocator, prog.items[i - 1], ranges.items);
        merge(&next);
        ranges.deinit(allocator);
        ranges = next;
    }
    defer ranges.deinit(allocator);

    var total: i64 = 0;
    for (ranges.items) |r| total += r.hi - r.lo + 1;
    return total;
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
        if (line.len <= 1) return;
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
test "part 1" {
    const result = try part1(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 3545), result);
}

test "part 2" {
    const result = try part2(std.testing.allocator, example);
    try std.testing.expectEqual(@as(i64, 40), result);
}
