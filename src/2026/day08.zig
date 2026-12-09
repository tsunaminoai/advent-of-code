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

// Advent of Code

//     [About][Events][Shop][Settings][Log Out]

// tsunaminoai 8*
//        y(2026)

//     [Calendar][AoC++][Sponsors][Leaderboards][Stats]

// Our sponsors help make Advent of Code possible:
// AXIS - 404: Your application not found! <embedded, cloud, Machine learning, fullstack> Save our Christmas - apply now and join our team!
// --- Day 8: Word Pass ---

// This mountain pass is the only entrance to a large underground neutrino collector, and so the Elves made sure to put a dedicated train station here for easy neutrino transportation.

// To access the facility, you need to know a special word which acts as the password for the pass. The pass password word used to be too easy to guess, so now the Elves instead generate it anticryptographically from a seed and some parameters (your puzzle input). Once generated, you can pass the pass password word challenge by passing the pass password word to the pass facility warden.

// The seed is a small string of letters that act as the starting point for the string extension algorithm. The algorithm lets you generate a much longer string of letters from the seed. The parameters tell you which letters in the much longer string are the actual password.

// The algorithm extends the seed into a much longer string over a series of steps. Each step takes the string from the previous step as input and produces a new, longer string. (On step 1, there is no previous step, and so its input is the seed.)

// On each step N (starting with N=1), find the N letters that start from the Nth letter in the string, and copy those letters in the reverse order to the end of the string. So, step 1 would use just the first letter of the string, step 2 would use the 2 letters starting with the 2nd letter in the string, step 3 would use the 3 letters starting with the 3rd letter in the string, and so on.

// For example, suppose you had the following situation:

// Seed: abcde
// Password start: 60
// Password length: 8

// First, use the algorithm to extend the seed until it is long enough to contain the password. In this diagram, ^ points at the letters that are about to be copied, and v points at where those letters ended up (in reverse order) after that step completed:

// Step 1:
// abcde
// ^    v
// abcdea

// Step 2:
// abcdea
//  ^^   vv
// abcdeacb

// Step 3:
// abcdeacb
//   ^^^   vvv
// abcdeacbedc

// Step 4:
// abcdeacbedc
//    ^^^^    vvvv
// abcdeacbedccaed

// Step 5:
// abcdeacbedccaed
//     ^^^^^      vvvvv
// abcdeacbedccaedebcae

// Step 6:
// abcdeacbedccaedebcae
//      ^^^^^^         vvvvvv
// abcdeacbedccaedebcaecdebca

// Step 7:
// abcdeacbedccaedebcaecdebca
//       ^^^^^^^             vvvvvvv
// abcdeacbedccaedebcaecdebcaaccdebc

// Step 8:
// abcdeacbedccaedebcaecdebcaaccdebc
//        ^^^^^^^^                  vvvvvvvv
// abcdeacbedccaedebcaecdebcaaccdebcdeaccdeb

// Step 9:
// abcdeacbedccaedebcaecdebcaaccdebcdeaccdeb
//         ^^^^^^^^^                        vvvvvvvvv
// abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccde

// Step 10:
// abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccde
//          ^^^^^^^^^^                               vvvvvvvvvv
// abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccd

// Step 11:
// abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccd
//           ^^^^^^^^^^^                                       vvvvvvvvvvv
// abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc

// Once the string is long enough to contain the password, it can be read from the string based on the "Password start" and "Password length" parameters:

// Password starting at 60th letter, 8 letters long:
// abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc
//                                                            ^^^^^^^^

// So, in this example, the password is dceacbed.

// Using the seed, password start, and password length given to you by the Elves, what is the password?

// To begin, get your puzzle input.

// Answer:

// You can also [Shareon Bluesky Twitter Mastodon] this puzzle.

// --- Part Two ---

// The pass facility warden says the pass password word does not pass. The Elves look worried for a moment, but then realize they forgot to tell you about a recent change to the security protocol:

// You need to add 100000000000000 to the "Password start" value.

// So, using the same example as before:

// Seed: abcde
// Password start: 60
// Password length: 8

// The actual password start value you would need to use in this example is 100000000000060. After running the string extension algorithm a bit longer, you can find the correct password in the extended string by looking at the 8 letters starting with the 100000000000060th letter: edebcaac.

// Add 100000000000000 to your password start. What is the new password?
