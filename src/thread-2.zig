const std = @import("std");

fn saudar(nome: []const u8, vezes: usize) void {
    for (0..vezes) |i| {
        std.debug.print("Olá, {s}! (mensagem {d})\n", .{ nome, i + 1 });
    }
}

pub fn main() !void {
    const thread = try std.Thread.spawn(.{}, saudar, .{ "Maria", 3 });
    thread.join();
}