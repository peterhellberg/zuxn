const Sandbox = @This();

const std = @import("std");
const mem = std.mem;
const Io = std.Io;

const file = @import("devices/file.zig");
const Varvara = @import("root").Varvara;

const logger = std.log.scoped(.uxn_varvara_sandbox);

io: Io,
base: Io.Dir,

pub fn init(io: Io, sandbox_dir: Io.Dir) Sandbox {
    return Sandbox{
        .io = io,
        .base = sandbox_dir,
    };
}

fn isWithinSandbox(candidate: []const u8, root: []const u8) bool {
    if (mem.eql(u8, candidate, root)) return true;

    if (!mem.startsWith(u8, candidate, root)) return false;

    // A matching prefix isn't sufficient: /sandbox-other
    // must not be considered inside /sandbox.
    if (root.len > 0 and root[root.len - 1] == std.fs.path.sep) {
        return true;
    }

    return candidate.len > root.len and
        candidate[root.len] == std.fs.path.sep;
}

pub fn filterFileAccess(
    dev: *file.File,
    data: ?*anyopaque,
    path: []const u8,
    mode: file.Mode,
) bool {
    _ = dev;

    var buffer_path: [std.c.PATH_MAX]u8 = undefined;
    var buffer_self: [std.c.PATH_MAX]u8 = undefined;

    const ptr: *const Sandbox = @ptrCast(@alignCast(data));

    const self_path = ptr.base.realPathFile(
        ptr.io,
        ".",
        &buffer_self,
    ) catch |e| {
        logger.warn("Failed to realpath(\".\"): {t}", .{e});
        return false;
    };

    const self = buffer_self[0..self_path];

    // First try resolving the complete target.
    const file_path = ptr.base.realPathFile(
        ptr.io,
        path,
        &buffer_path,
    ) catch |e| {
        // A missing target can be valid when creating a file.
        if (e == error.FileNotFound and mode == .write) {
            const parent = std.fs.path.dirname(path) orelse ".";

            const parent_path = ptr.base.realPathFile(
                ptr.io,
                parent,
                &buffer_path,
            ) catch |parent_err| {
                logger.debug(
                    "Failed to resolve parent of \"{s}\": {t}",
                    .{ path, parent_err },
                );
                return false;
            };

            const resolved_parent = buffer_path[0..parent_path];

            if (!isWithinSandbox(resolved_parent, self)) {
                logger.warn(
                    "Preventing out-of-sandbox write to {s}",
                    .{path},
                );
                return false;
            }

            return true;
        }

        return false;
    };

    const resolved_path = buffer_path[0..file_path];

    if (!isWithinSandbox(resolved_path, self)) {
        logger.warn(
            "Preventing out-of-sandbox {s} access to {s}",
            .{ @tagName(mode), resolved_path },
        );
        return false;
    }

    return true;
}

pub fn install(box: *const Sandbox, file_dev: *file.File) error{AccessFilterNotSupported}!void {
    if (!@hasDecl(file.File, "setAccessFilter")) {
        return error.AccessFilterNotSupported;
    }

    file_dev.setAccessFilter(@constCast(box), filterFileAccess);
}
