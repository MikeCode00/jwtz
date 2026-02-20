const std = @import("std");

pub const Header = struct {
    alg: []const u8,
    typ: []const u8,
    pub fn default() Header {
        return Header{ .alg = "HS256", .typ = "JWT" };
    }
};

pub const Claims = struct {
    sub: []const u8,
    name: []const u8,
    iat: i64,
    exp: i64,

    const Self = @This();

    pub fn init(sub: []const u8) Claims {
        return Claims{ .sub = sub, .name = "", .iat = get_Iat(), .exp = get_Iat() + 3600 };
    }

    pub fn set_exp(self: *Self, exp_time: i64) void {
        self.exp = self.exp + exp_time;
    }

    fn get_Iat() i64 {
        const now_ms = std.time.milliTimestamp();

        return @divFloor(now_ms, 1000);
    }
};
