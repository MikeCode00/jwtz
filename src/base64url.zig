const std = @import("std");

const alphabet_chars = std.base64.url_safe_alphabet_chars;

pub fn encode(input: []const u8, allocator: std.mem.Allocator) ![]const u8 {
    var encoder = std.base64.Base64Encoder.init(alphabet_chars, null);

    const size = encoder.calcSize(input.len);

    const buf = try allocator.alloc(u8, size);
    //avoid memory leak , free the memory .
    errdefer allocator.free(buf);
    return encoder.encode(buf, input);
}

pub fn decode(allocator: std.mem.Allocator, data: []const u8) ![]u8 {
    var decoder = std.base64.Base64Decoder.init(alphabet_chars, null);
    const size = try decoder.calcSizeForSlice(data);
    const buffer = try allocator.alloc(u8, size);
    errdefer allocator.free(buffer);
    try decoder.decode(buffer, data);
    return buffer;
}
