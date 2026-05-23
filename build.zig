const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const test_step = b.step("test", "Run unit tests");

    const mvzr_dep = b.dependency("mvzr", .{
        .target = target,
        .optimize = optimize,
    });

    const lib_module = b.createModule(.{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    const lib = b.addLibrary(.{
        .name = "aoc",
        .root_module = lib_module,
        .linkage = .static,
    });
    b.installArtifact(lib);

    const run_all_step = b.step("run", "Run all days");

    for (1..10) |n| {
        const day_file = b.fmt("src/2024/day{}.zig", .{n});

        const day_module = b.createModule(.{
            .root_source_file = b.path(day_file),
            .target = target,
            .optimize = optimize,
        });
        day_module.addImport("mvzr", mvzr_dep.module("mvzr"));

        const exe_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        });
        exe_module.addImport("day", day_module);

        const exe = b.addExecutable(.{
            .name = b.fmt("aoc_{}", .{n}),
            .root_module = exe_module,
        });
        b.installArtifact(exe);

        const run_cmd = b.addRunArtifact(exe);
        run_cmd.step.dependOn(b.getInstallStep());
        const run_step = b.step(b.fmt("run_{}", .{n}), b.fmt("Run the day {}", .{n}));
        run_step.dependOn(&run_cmd.step);
        run_all_step.dependOn(run_step);

        const day_test_module = b.createModule(.{
            .root_source_file = b.path(day_file),
            .target = target,
            .optimize = optimize,
        });
        day_test_module.addImport("mvzr", mvzr_dep.module("mvzr"));

        const day_tests = b.addTest(.{
            .root_module = day_test_module,
        });
        const run_day_tests = b.addRunArtifact(day_tests);
        test_step.dependOn(&run_day_tests.step);
    }

    const lib_unit_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/root.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    test_step.dependOn(&b.addRunArtifact(lib_unit_tests).step);

    const exe_unit_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    test_step.dependOn(&b.addRunArtifact(exe_unit_tests).step);
}
