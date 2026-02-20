jwtz is a lightweight and easy-to-use JSON Web Token (JWT) library for Zig.

Install

To add jwtz to your Zig project, run:
```
zig fetch --save git+https://github.com/MikeCode00/jwtz
```
Configure build.zig

In your build.zig file, add the dependency inside the build function:
```
const jwtz = b.dependency("jwtz", .{});
exe.root_module.addImport("jwtz", jwtz.module("jwtz"));
```
Example Usage (main.zig)

```
const std = @import("std");

const jwtz = @import("jwtz");

pub fn main() !void {
    // Initialize allocator
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    // Create header, claims, and secret
    const claims = jwtz.Claims.init("01");
    const header = jwtz.Header.default();
    const secret = "secret";
    // Sign a token
    const token = try jwtz.sign(allocator, header, claims, secret);
    std.debug.print("token : {s}\n", .{token});
    // Verify the token
    const c = try jwtz.verify(allocator, token, secret);
    std.debug.print("sub : {s}\n", .{c.sub});
}
```