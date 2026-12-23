const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // --------------------------- LIB ---------------------------
    // addModule creates a module and exposes the library as a zig package for other projects
    const lib_mod = b.addModule("eui", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    // showcase of emitting a static and dynamic library artifacts
    const lib_static = b.addLibrary(.{
        .name = "eui",
        .root_module = lib_mod,
        .linkage = .static,
    });
    b.installArtifact(lib_static);
    const lib_shared = b.addLibrary(.{
        .name = "eui",
        .root_module = lib_mod,
        .linkage = .dynamic,
    });
    b.installArtifact(lib_shared);

    // --------------------------- EXE ---------------------------
    // this package is a library, the executable artifact is just for testing purposes
    const exe = b.addExecutable(.{
        .name = "eui",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "eui", .module = lib_mod },
            },
        }),
    });
    b.installArtifact(exe);

    // Run step
    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();

    // ------------------------- CHECK FOR ZLS --------------------------
    // see https://zigtools.org/zls/guides/build-on-save/
    const exe_check = b.addExecutable(.{
        .name = "eui",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "eui", .module = lib_mod },
            },
        }),
    });
    // Note there is no `b.installArtifact(exe_check);` here.
    // The "check" step which will be detected by ZLS and automatically enable Build-On-Save.
    const check = b.step("check", "This step is for ZLS build-on-save.");
    check.dependOn(&exe_check.step);

    // ------------------------------ TEST ------------------------------
    // Create a test step (run this with "zig build test") to run all tests in src/tests.zig
    const tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/tests.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    const run_tests = b.addRunArtifact(tests);
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_tests.step);
}
