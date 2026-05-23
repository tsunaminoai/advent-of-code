const std = @import("std");
const root = @import("root.zig");

const Day = @import("day");

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();

    const alloc = gpa.allocator();
    var io_impl = std.Io.Threaded.init(alloc, .{});
    defer io_impl.deinit();
    const io = io_impl.io();

    var d = try root.Day.init(alloc, io, Day.DayNumber, Day.part1, Day.part2);
    defer d.deinit();
    d.part1.expectedResult = Day.Answer1;
    d.part2.expectedResult = Day.Answer2;

    _ = d.run(io);
}
