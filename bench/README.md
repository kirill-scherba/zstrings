# UTF-8 extraction benchmark

Run `sh bench/run.sh` from the repository root on Linux with Zig, Go, cc, GNU strings, Perl and standard GNU utilities. The script builds temporary executables, checks Zig and Go stdout with cmp, then times nine runs per tool in rotating order after warm-up. Rows z, g and s report median wall time in microseconds and median peak RSS in KiB (wait4). They include process startup and file reads, with output sent to /dev/null. A nonzero exit invalidates the run.

## Sample results, 2026-12-17

Linux x86-64, Ryzen 9 3900, Zig 0.17.1 ReleaseFast, Go 1.27.4 default optimization, GNU Binutils 2.47. Both custom binaries are stripped. Inputs are local executables and a repeated mixed UTF-8 record with control bytes and invalid data. Files were warm in cache. Host load and CPU scheduling were uncontrolled.

| Input | Bytes | Zig ms | Go ms | GNU ms | Zig and Go lines each | GNU lines |
|---|---:|---:|---:|---:|---:|---:|
| bash | 1195144 | 12.66 | 13.47 | 8.95 | 6907 | 6468 |
| go | 15984672 | 152.65 | 143.63 | 103.42 | 185113 | 183462 |
| zig | 25750704 | 221.71 | 229.02 | 166.34 | 77191 | 75599 |
| mixed | 47000000 | 419.69 | 305.16 | 281.89 | 2000000 | 1000000 |

| Tool | Median peak RSS range (KiB) | Executable bytes |
|---|---:|---:|
| Zig | 592–624 | 237320 |
| Go | 5648–5712 | 1560736 |
| GNU | 2464–2572 | 31320 |

Zig and Go produced byte-identical output for all four inputs. GNU strings -a -n 4 in the C locale uses different character rules and links shared libraries. Its time and file size are context only. RSS includes runtime and resident code pages. These measurements describe this implementation and workload only.

The Zig CLI and scanner occupy 110 lines before test blocks (136 including tests). The Go reference uses 87 lines without tests. Both counts include whitespace. Go uses bufio.ReadRune, while Zig explicitly carries partial UTF-8 sequences across reads.
