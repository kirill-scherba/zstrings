const std = @import("std");
const Scanner = @import("scanner.zig");

pub fn main(init: std.process.Init) void {
    run(init) catch |err| {
        std.debug.print("zstrings: {s}\nUsage: zstrings [-n MIN] [FILE]\n", .{@errorName(err)});
        std.process.exit(1);
    };
}

fn run(init: std.process.Init) !void {
    const io = init.io;
    const alloc = init.arena.allocator();
    const args = try init.minimal.args.toSlice(alloc);
    var i: usize = 1;
    var min: usize = 4;
    if (i < args.len and std.mem.eql(u8, args[i], "-n")) {
        i += 1;
        if (i >= args.len) return error.MissingMinimum;
        const digits = args[i];
        for (digits) |c| if (c < '0' or c > '9') return error.InvalidMinimum;
        min = std.fmt.parseInt(usize, digits, 10) catch return error.InvalidMinimum;
        if (min == 0 or min > std.math.maxInt(usize) / 4) return error.InvalidMinimum;
        i += 1;
    }
    if (args.len > i + 1) return error.TooManyArguments;
    const path: []const u8 = if (i < args.len) args[i] else "-";
    const stdin = std.mem.eql(u8, path, "-");
    if (!stdin and std.mem.startsWith(u8, path, "-")) return error.UnknownOption;
    const file = if (stdin) std.Io.File.stdin() else try std.Io.Dir.cwd().openFile(io, path, .{});
    defer if (!stdin) file.close(io);

    var input: [16384]u8 = undefined;
    var output: [16384]u8 = undefined;
    var writer = std.Io.File.stdout().writerStreaming(io, &output);
    var scan = Scanner.init(&writer.interface, try alloc.alloc(u8, min * 4));
    while (true) {
        const n = file.readStreaming(io, &.{&input}) catch |err| switch (err) {
            error.EndOfStream => break,
            else => return err,
        };
        if (n == 0) break;
        try scan.feed(input[0..n]);
    }
    try scan.finish();
    try writer.interface.flush();
}

test {
    _ = Scanner;
}
