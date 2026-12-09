const std = @import("std");

pub const DayNumber = 8;

// Automatically embedded at compile time
pub const data = @embedFile("data/day08.txt");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = input; // autofix
    const params = Params{
        .seed = "cnksbfmp",
        .start = 1315,
        .len = 16,
    };
    const sol = try anticrypt(allocator, params);
    defer allocator.free(sol);
    std.debug.print("Password: {s}\n", .{sol});
    return 0;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    _ = input; // autofix
    const params = Params{
        .seed = "cnksbfmp",
        .start = 1315 + 100_000_000_000_000,
        .len = 16,
    };
    const sol = try anticrypt(allocator, params);
    defer allocator.free(sol);
    std.debug.print("Password: {s}\n", .{sol});
    return 0;
}

const Params = struct {
    seed: []const u8,
    start: usize,
    len: usize,
};
fn total(s: u128, n: u128) u128 {
    return s + n * (n + 1) / 2;
}
fn charAt(seed: []const u8, p0: usize) u8 {
    var p: u128 = p0;
    const s: u128 = seed.len;
    while (p >= s) {
        var lo: u128 = 1;
        var hi: u128 = 1 << 32;
        while (lo < hi) {
            const mid = @divFloor(lo + hi, 2);
            if (total(s, mid) > @as(u128, @intCast(p)))
                hi = mid
            else
                lo = mid + 1;
        }
        const n = lo;
        const prev = total(s, n - 1);
        if (prev > p) std.debug.panic("p={} n={} prev={}\n", .{ p, n, prev });
        const k = p - prev;
        p = 2 * n - 2 - k;
    }
    return seed[@intCast(p)];
}
fn anticrypt(alloc: std.mem.Allocator, params: Params) ![]u8 {
    const sol = try alloc.alloc(u8, params.len);
    for (sol, 0..) |*c, i| c.* = charAt(params.seed, params.start - 1 + i);
    return sol;
}
test "part 1" {
    const example =
        Params{
            .seed = "abcde",
            .start = 60,
            .len = 8,
        };

    const result = try anticrypt(std.testing.allocator, example);
    defer std.testing.allocator.free(result);

    try std.testing.expectEqualStrings("dceacbed", result);
}

test "part 2" {
    const example =
        Params{
            .seed = "abcde",
            .start = 60 + 100000000000000,
            .len = 8,
        };

    const result = try anticrypt(std.testing.allocator, example);
    defer std.testing.allocator.free(result);

    try std.testing.expectEqualStrings("edebcaac", result);
}
