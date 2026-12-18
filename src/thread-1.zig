const std = @import("std");

fn minhaFuncao() void {
    std.debug.print("Thread iniciada!\n", .{});
    std.time.sleep(2 * std.time.ns_per_s);
    std.debug.print("Thread finalizada!\n", .{});
}

pub fn main() !void {
    const thread = try std.Thread.spawn(.{}, minhaFuncao, .{});
    thread.join();
    std.debug.print("Programa principal finalizado!\n", .{});
}