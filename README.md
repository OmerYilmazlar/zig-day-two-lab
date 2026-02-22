# Zig Day Two – Memory Playground

Day Two of learning Zig.

After building a DLL and a hash tool on Day One, I wanted to focus purely on memory. This small experiment explores how Zig handles stack vs heap allocation, allocators, and safety checks in Debug mode.

---

## What This Project Does

`memory_playground.zig` demonstrates:

- Stack allocation (fixed-size arrays)
- Heap allocation using `page_allocator`
- Arena allocator pattern ("allocate many, free once")
- Debug-mode bounds checking
- An intentional out-of-bounds write behind a `--bad` flag

The goal was to understand how Zig enforces memory safety without a garbage collector.

---

## Build & Run (Windows)

### Normal Run

```powershell
zig run .\memory_playground.zig
```

You'll see safe memory examples and a note about `--bad`.

### Trigger Runtime Safety Check

```powershell
zig run .\memory_playground.zig -- --bad
```

This intentionally triggers a bounds check panic in Debug mode, demonstrating how Zig prevents undefined behavior.

---

## What I Learned

- **Allocators are explicit** in Zig. Nothing is hidden.
- **`defer`** makes manual memory cleanup straightforward.
- Zig can catch some memory bugs **at compile time**.
- **Debug mode** actively protects you from unsafe memory access.
- **Release builds** let you trade safety checks for performance.

This project is not meant to be a production tool — just a learning exercise to better understand Zig's memory model from a systems and security perspective.

---

## License

MIT