const std = @import("std");
const Scanner = @This();

out: *std.Io.Writer,
prefix: []u8,
used: usize = 0,
count: usize = 0,
seq: [4]u8 = undefined,
have: usize = 0,
need: usize = 0,

pub fn init(out: *std.Io.Writer, prefix: []u8) Scanner {
    std.debug.assert(prefix.len > 0 and prefix.len % 4 == 0);
    return .{ .out = out, .prefix = prefix };
}

fn delimiter(self: *Scanner) !void {
    if (self.count == self.prefix.len / 4) try self.out.writeByte('\n');
    self.count = 0;
    self.used = 0;
    self.have = 0;
}

pub fn feed(self: *Scanner, bytes: []const u8) !void {
    for (bytes) |b| {
        // A non-continuation can start a new character after a broken sequence.
        if (self.have != 0 and b & 0xc0 != 0x80) try self.delimiter();
        if (self.have == 0) {
            self.need = std.unicode.utf8ByteSequenceLength(b) catch {
                try self.delimiter();
                continue;
            };
        }
        self.seq[self.have] = b;
        self.have += 1;
        if (self.have < self.need) continue;
        self.have = 0;
        const raw = self.seq[0..self.need];
        const cp = std.unicode.utf8Decode(raw) catch {
            try self.delimiter();
            continue;
        };
        if (cp < 32 or (cp >= 127 and cp <= 159)) {
            try self.delimiter();
            continue;
        }
        const min = self.prefix.len / 4;
        if (self.count == min) {
            try self.out.writeAll(raw);
        } else {
            @memcpy(self.prefix[self.used..][0..raw.len], raw);
            self.used += raw.len;
            self.count += 1;
            if (self.count == min) try self.out.writeAll(self.prefix[0..self.used]);
        }
    }
}

pub fn finish(self: *Scanner) !void {
    try self.delimiter();
}

test "every split, including malformed sequences and truncated EOF" {
    const input = "\x00кот\x00кофе🐪\xe2ABCD\u{85}  OK\xff\xfflast\xf0\x9f";
    for (0..input.len + 1) |i| {
        var buf: [128]u8 = undefined;
        var prefix: [16]u8 = undefined;
        var out = std.Io.Writer.fixed(&buf);
        var scan = init(&out, &prefix);
        try scan.feed(input[0..i]);
        try scan.feed(input[i..]);
        try scan.finish();
        try std.testing.expectEqualStrings("кофе🐪\nABCD\n  OK\nlast\n", out.buffered());
    }
}

test "one byte at a time, reject overlong encoding" {
    var buf: [128]u8 = undefined;
    var prefix: [8]u8 = undefined;
    var out = std.Io.Writer.fixed(&buf);
    var scan = init(&out, &prefix);
    for ("🐪茶\xc0\xafOK") |b| try scan.feed(&.{b});
    try scan.finish();
    try std.testing.expectEqualStrings("🐪茶\nOK\n", out.buffered());
}
