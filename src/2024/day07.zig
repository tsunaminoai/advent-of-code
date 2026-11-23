const std = @import("std");
const Array = std.ArrayList;
const tst = std.testing;

const lib = @import("lib.zig");
const Error = lib.Error;

pub const DayNumber = 7;
pub const data = @embedFile("data/7.txt");

pub const Answer1 = 12553187650171;
pub const Answer2 = 0;

const Equation = struct {
    result: i64,
    operands: Array(i64),
    valid_mask: ?usize = null,
    allocator: std.mem.Allocator,

    pub fn init(alloc: std.mem.Allocator, in: []const u8) !Equation {
        const colon = std.mem.indexOfScalar(u8, in, ':') orelse return error.InvalidEq;
        const res = try std.fmt.parseInt(i64, in[0..colon], 10);
        var list: Array(i64) = .empty;
        var iter = std.mem.splitScalar(u8, in[colon + 2 ..], ' ');
        while (iter.next()) |num| {
            try list.append(alloc, try std.fmt.parseInt(i64, num, 10));
        }

        return .{
            .allocator = alloc,
            .result = res,
            .operands = list,
        };
    }
    pub fn deinit(self: *Equation, alloc: std.mem.Allocator) void {
        self.operands.deinit(alloc);
    }

    pub fn format(self: Equation, _: anytype, _: anytype, writer: anytype) !void {
        try writer.print("{} = ", .{self.result});
        for (self.operands.items, 0..) |num, idx| {
            const select = @as(usize, @intCast(1)) << @intCast(idx);
            try writer.print("{}", .{num});
            if (self.valid_mask) |mask| {
                if (idx < self.operands.items.len - 1) {
                    try writer.print(" {s} ", .{if (mask & (select) == select) "*" else "+"});
                }
            } else if (idx < self.operands.items.len - 1) try writer.writeAll(" ? ");
        }
    }
    const Operator = *const fn (i64, i64) i64;
    pub fn eval(self: Equation, op: Operator) i64 {
        return op(self.operands.items[0], self.operands.items[1]);
    }
    pub fn can_be_evaluated(self: *Equation, alloc: std.mem.Allocator) !bool {
        var opns = try self.operands.clone(alloc);
        defer opns.deinit(alloc);

        var acc: i64 = 0;
        const num_operands = opns.items.len;
        const operations: usize = @as(usize, @intCast(1)) << @intCast(num_operands - 1);
        for (0..operations) |op_vec| {
            acc = opns.items[0];
            for (0..num_operands - 1) |op_idx| {
                const left = acc;
                const right = opns.items[op_idx + 1];
                const op = blk: {
                    const select = @as(usize, @intCast(1)) << @intCast(op_idx);

                    if (op_vec & (select) == select) {
                        break :blk &Mul;
                    } else {
                        break :blk &Add;
                    }
                };

                acc = op(left, right);
            }

            if (acc == self.result) {
                self.valid_mask = op_vec;
                return true;
            }
        }
        return false;
    }
};
test {
    var eq = try Equation.init(tst.allocator, "292: 11 6 16 20");
    defer eq.deinit(tst.allocator);
}
test {
    var eq2 = try Equation.init(tst.allocator, "44: 2 2 2 2 2 2 2");
    defer eq2.deinit(tst.allocator);
    try tst.expect(try eq2.can_be_evaluated(tst.allocator));
}
fn Mul(left: i64, right: i64) i64 {
    return left * right;
}
fn Add(left: i64, right: i64) i64 {
    return left + right;
}

pub fn part1(in: []const u8) i64 {
    var ret: i64 = 0;
    var iter = std.mem.splitScalar(u8, in, '\n');
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    var eqs: Array(Equation) = .empty;
    defer eqs.deinit(alloc);

    while (iter.next()) |line| {
        if (line.len == 0) continue;
        var eq = Equation.init(alloc, line) catch unreachable;
        defer eq.deinit(alloc);
        if ((eq.can_be_evaluated(alloc) catch unreachable)) {
            ret += eq.result;
        }
    }
    return ret;
}
pub fn part2(in: []const u8) i64 {
    const ret: i64 = 0;
    _ = in;
    return ret;
}

const test_input =
    \\190: 10 19
    \\3267: 81 40 27
    \\83: 17 5
    \\156: 15 6
    \\7290: 6 8 6 15
    \\161011: 16 10 13
    \\192: 17 8 14
    \\21037: 9 7 18 13
    \\292: 11 6 16 20
;

test {
    // try std.testing.expectEqual(3749, part1(std.testing.allocator,test_input));
    try std.testing.expectEqual(0, part2(std.testing.allocator, test_input));
}

fn generate_combinations_fn(
    choices: []const OpFn,
    combination: []OpFn,
    pos: usize,
    patterns: *Array([]OpFn),
    alloc: std.mem.Allocator,
) !void {
    if (pos == combination.len) {
        try patterns.append(alloc, combination);
        return;
    }

    for (choices) |choice_fn| {
        combination[pos] = choice_fn;
        try generate_combinations_fn(
            choices,
            combination,
            pos + 1,
            patterns,
            alloc,
        );
    }
    return;
}

const OpFn = *const fn (i64, i64) i64;
const OpChoices = &[_]OpFn{
    &Add,
    &Mul,
};

test "recursion with function pointers" {}

fn eval_patterns(check: i64, operands: []const i64, patterns: [][]OpFn) ?[]OpFn {
    for (patterns) |pat| {
        std.debug.print("Pattern: {any} = ", .{pat});
        var acc: i64 = operands[0];
        for (pat, 0..) |op, i| {
            acc = op.*(acc, operands[i + 1]);
        }
        std.debug.print("{}\n", .{acc});
        if (acc == check) return pat;
    }
    return null;
}
