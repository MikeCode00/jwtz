const std = @import("std");
const base64url = @import("base64url.zig");
const jwt = @import("jwt.zig");
const json = @import("json.zig");

pub fn sign(allocator: std.mem.Allocator, header: jwt.Header, claims: jwt.Claims, secret: []const u8) ![]u8 {
    // defer and errdefer,defer after function call ,errdefer ,only defer after err
    const header_json = try json.parse(allocator, header);
    defer allocator.free(header_json);
    const claims_json = try json.parse(allocator, claims);
    defer allocator.free(claims_json);

    const header_base64url = try base64url.encode(header_json, allocator);
    defer allocator.free(header_base64url);
    const claims_base64url = try base64url.encode(claims_json, allocator);
    defer allocator.free(claims_base64url);

    const header_claims = try std.fmt.allocPrint(allocator, "{s}.{s}", .{ header_base64url, claims_base64url });
    defer allocator.free(header_claims);

    var hmac = std.crypto.auth.hmac.sha2.HmacSha256.init(secret);
    hmac.update(header_claims);
    var out: [32]u8 = undefined;
    hmac.final(&out);

    const out_base64url = try base64url.encode(&out, allocator);
    defer allocator.free(out_base64url);

    const token = try std.fmt.allocPrint(allocator, "{s}.{s}.{s}", .{ header_base64url, claims_base64url, out_base64url });
    errdefer allocator.free(token);
    return token;
}

pub fn verify(allocator: std.mem.Allocator, token: []const u8, secret: []const u8) !jwt.Claims {
    var iter = std.mem.splitAny(u8, token, ".");
    const header = iter.next();
    const payload = iter.next();
    const signature = iter.next();
    if (signature) |s| if (header) |h| if (payload) |p| {
        const decode_token = try base64url.decode(allocator, s);
        defer allocator.free(decode_token);

        var out: [32]u8 = undefined;
        const message = try std.fmt.allocPrint(allocator, "{s}.{s}", .{ h, p });
        defer allocator.free(message);

        std.crypto.auth.hmac.sha2.HmacSha256.create(&out, message, secret);
        // check length
        if (decode_token.len != 32) return TokenError.InvalidToken;
        // const eql
        if (std.crypto.timing_safe.eql([32]u8, out[0..].*, decode_token[0..out.len].*)) {
            const payload_json = try base64url.decode(allocator, p);
            defer allocator.free(payload_json);

            const parsed = try std.json.parseFromSlice(jwt.Claims, allocator, payload_json, .{ .allocate = .alloc_always });
            defer parsed.deinit();

            var claims = parsed.value;

            const now_time = @divFloor(std.time.milliTimestamp(), 1000);

            if (claims.exp >= now_time) {
                claims.sub = try allocator.dupe(u8, claims.sub);
                claims.name = try allocator.dupe(u8, claims.name);
                return claims;
            } else {
                return TokenError.TokenExpired;
            }
        } else {
            return TokenError.TokenVerifyFailed;
        }
    };

    return TokenError.InvalidToken;
}

const TokenError = error{
    InvalidToken,
    TokenExpired,
    TokenVerifyFailed,
};
