/// This package is a library, the main.zig file is only for testing purposes.
const std = @import("std");
const Io = std.Io;
const log = std.log;

const Eui48 = @import("eui").Eui48;
const Eui64 = @import("eui").Eui64;

pub fn main(init: std.process.Init) !void {
    _ = init.io;

    const a = Eui48.fromLiteral("01-23-45-67-89-AB") catch unreachable;
    const b = Eui64.fromLiteral("01-23-45-67-89-AB-CD-EF") catch unreachable;

    log.info("Eui48 {f}", .{a});
    log.info("Eui64 {f}", .{b});
}
