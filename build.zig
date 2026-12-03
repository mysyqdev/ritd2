const std = @import("std");
const rl = @import("raylib");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const platform = b.option(rl.PlatformBackend, "platform", "select the platform") orelse rl.PlatformBackend.glfw;

    const raylib_dep = b.dependency("raylib", .{
        .target = target,
        .optimize = optimize,
        .platform = platform,
    });
    const raylib_artifact = raylib_dep.artifact("raylib");

    if (platform == .sdl3) {
        if (b.lazyDependency("sdl3", .{ .optimize = optimize, .target = target })) |dep| {
            raylib_artifact.root_module.linkLibrary(dep.artifact("SDL3"));
        }
    }

    var exe_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    exe_mod.addImport("raylib", raylib_dep.module("raylib"));

    const run_step = b.step("run", "Run the app");

    // web exports are completely separate
    if (target.query.os_tag == .emscripten) {
        const emsdk = rl.emsdk;
        const wasm = b.addLibrary(.{
            .name = "index",
            .root_module = exe_mod,
        });

        const install_dir: std.Build.InstallDir = .{ .custom = "web" };
        const html_filename = b.fmt("{s}.html", .{wasm.name});
        const emcc_flags = emsdk.emccDefaultFlags(b.allocator, .{ .optimize = optimize });
        const emcc_settings = emsdk.emccDefaultSettings(b.allocator, .{ .optimize = optimize });

        const emcc_step = try emsdk.emccStep(b, &.{}, &.{ raylib_artifact, wasm }, .{
            .optimize = optimize,
            .flags = emcc_flags,
            .settings = emcc_settings,
            // .shell_file_path = raylib_dep.builder.dependency("raylib", .{}).path("src/shell.html"),
            .shell_file_path = b.path("../../raylib/src/minshell.html"),
            .install_dir = install_dir,
            // .preload_paths = &.{.{ .src_path = b.path("resources"), .virtual_path = "resources" }},
            .out_file_name = html_filename,
        });

        b.getInstallStep().dependOn(emcc_step);

        const emrun_step = try emsdk.emrunStep(
            b,
            b.graph.path(.install_prefix, b.fmt("web/{s}", .{html_filename})),
            &.{},
        );

        emrun_step.dependOn(emcc_step);
        run_step.dependOn(emrun_step);
    } else {
        const exe = b.addExecutable(.{
            .name = "main",
            .root_module = exe_mod,
            .use_lld = target.result.os.tag == .windows,
        });
        b.installArtifact(exe);

        const run_cmd = b.addRunArtifact(exe);
        run_cmd.step.dependOn(b.getInstallStep());

        run_step.dependOn(&run_cmd.step);
    }
}
