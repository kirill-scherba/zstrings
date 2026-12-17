# zstrings status

2026-12-17. Working v0.1.0 prototype. No release yet.

## Verified on Linux x86-64 with Zig 0.17.1

- Replaced the greeting with a streaming UTF-8 scanner and CLI. Input and output buffers are 16 KiB each. Prefix storage is four bytes per requested code point.
- zig test src/main.zig passed all three entries, including two scanner tests for split input, malformed bytes, Unicode controls and EOF.
- Built an executable via shell. Checked stdin, explicit dash, file input, empty input, minimum length, invalid arguments and missing files. A four-byte camel starting at byte offset 16383 survived a buffer boundary in a run over one million bytes long. Output matched byte for byte including the added newline.
- AnyText Dev MCP shell works. The previous build setting used an invalid flag. Use zig build-exe src/main.zig -fno-emit-bin for compile checks.

- sh tests/cli.sh passed on Linux. The script builds a temporary executable and checks stdout, stderr, exit behavior, UTF-8 boundaries and the $30 regression case.

- bench/run.sh passed on Linux. Go and Zig output matched byte for byte on four inputs. See bench/README.md for results and limitations.

## Next task

Test on Windows and macOS, and review the memory policy for large minimum lengths before release. UTF-16 and offsets remain deferred.

## 2026-12-18 packaging

- Added GitHub Actions preview builds and release publishing on vMAJOR.MINOR.PATCH tag pushes.
- Linux unit and CLI checks passed. Cross-built all five archives, checked SHA256SUMS and extracted the archives (ZIP integrity tested). Ran the Linux x86-64 binary against UTF-8 input at the default minimum and -n 3.
- Pending: first GitHub Actions run and native execution on the other four targets. No tag created.
