const std = @import("std");

pub fn main() !void {
    std.debug.print("\n=== Zig Memory Playground (safe demos) ===\n", .{});

    // 1) STACK: fixed-size array lives on the stack
    {
        var stack_buf: [16]u8 = undefined;
        @memset(&stack_buf, 0);
        stack_buf[0] = 'O';
        stack_buf[1] = 'K';
        std.debug.print("Stack buffer: {s}\n", .{stack_buf[0..2]});
    }

    // 2) HEAP (page allocator): allocate + free manually
    {
        const A = std.heap.page_allocator;
        const bytes = try A.alloc(u8, 16);
        defer A.free(bytes);

        @memset(bytes, 0);
        std.mem.copyForwards(u8, bytes[0..5], "hello");
        std.debug.print("Heap (page_allocator): {s}\n", .{bytes[0..5]});
    }

    // 3) Manual allocator switching: use an arena allocator
    // Arena is great for "allocate lots, free all at once".
    {
        var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
        defer arena.deinit();
        const A = arena.allocator();

        const a = try A.alloc(u8, 5);
        const b = try A.alloc(u8, 5);
        std.mem.copyForwards(u8, a, "abcde");
        std.mem.copyForwards(u8, b, "12345");
        std.debug.print("Arena alloc A: {s}, B: {s}\n", .{ a, b });

        // Note: no individual free() calls; arena.deinit() frees everything.
    }

    // 4) Intentional memory errors (safely demonstrated)
    // These are behind a flag so you don't crash by accident.
    const allocator = std.heap.page_allocator;
    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    const do_bad = (args.len >= 2) and std.mem.eql(u8, args[1], "--bad");
    if (!do_bad) {
        std.debug.print(
            "\nRun with '--bad' to see safety checks trigger (Debug mode).\n",
            .{},
        );
        return;
    }

    std.debug.print("\n=== Triggering safety checks (Debug mode) ===\n", .{});

    // (A) Out-of-bounds write -> runtime trap in Debug
    // Use a volatile value to prevent compile-time detection
    {
        var buf: [4]u8 = .{ 1, 2, 3, 4 };
        var i: usize = 10; // Use 'var' instead of 'const'
        // Make it volatile so compiler can't optimize it away
        _ = @as(*volatile usize, &i);
        std.debug.print("About to OOB write at index {}...\n", .{i});
        buf[i] = 99; // intentional bug: should trap at runtime in Debug
    }

    // If we get here (we won't in Debug mode), try use-after-free
    // (B) Use-after-free example
    {
        const A = std.heap.page_allocator;
        const p = try A.alloc(u8, 8);
        A.free(p);
        std.debug.print("About to use-after-free...\n", .{});
        p[0] = 42; // intentional bug: undefined behavior
    }
}
