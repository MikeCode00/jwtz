const std = @import("std");

pub fn parse(allocator: std.mem.Allocator, input: anytype) ![]const u8 {
    var writer = std.Io.Writer.Allocating.init(allocator);
    defer writer.deinit();

    var stringifer = std.json.Stringify{ .options = .{}, .writer = &writer.writer };

    try stringifer.write(input);

    const json_string = try writer.toOwnedSlice();

    return json_string;
}
