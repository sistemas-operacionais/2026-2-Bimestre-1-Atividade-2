const std = @import("std");

fn trabalhador(numero: usize, tempo_trabalho: u64) void {
    std.debug.print("Trabalhador {d} começou\n", .{numero});
    std.time.sleep(tempo_trabalho * std.time.ns_per_s);
    std.debug.print("Trabalhador {d} terminou (levou {d}s)\n", .{ numero, tempo_trabalho });
}

pub fn main() !void {
    std.debug.print("Iniciando 5 trabalhadores...\n", .{});
    const inicio = std.time.milliTimestamp();

    var threads: [5]std.Thread = undefined;

    for (&threads, 0..) |*t, i| {
        t.* = try std.Thread.spawn(.{}, trabalhador, .{ i, 2 });
    }

    for (threads) |t| {
        t.join();
    }

    const fim = std.time.milliTimestamp();
    const tempo_total: f64 = @as(f64, @floatFromInt(fim - inicio)) / 1000.0;

    std.debug.print("\nTodos os trabalhadores terminaram!\n", .{});
    std.debug.print("Tempo total: {d:.2}s\n", .{tempo_total});
    std.debug.print("(Se fosse sequencial, levaria ~10s)\n", .{});
}