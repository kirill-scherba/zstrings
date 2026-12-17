# zstrings

![Baron the camel spots $30 on a reel of binary data](docs/zstrings-banner.webp)

A lightweight Unicode-aware string extractor for binary files, written in Zig.

Status: v0.1.0 prototype tested on Linux x86-64 with Zig 0.17.1.

## Install

Download the archive for your system and SHA256SUMS from the same
[GitHub release](https://github.com/kirill-scherba/zstrings/releases).
Binaries become available after the first successful version tag build.
Zig is only needed to build from source.

- Linux: x86_64 or aarch64 (ARM64).
- macOS: x86_64 (Intel) or aarch64 (Apple Silicon). Builds are not notarized.
- Windows x64: compare the archive hash from PowerShell's Get-FileHash with SHA256SUMS, extract the ZIP, and run .\zstrings.exe from PowerShell.

On Linux x86-64, run the following in the download directory:

```sh
archive=zstrings-x86_64-linux.tar.gz
grep "  $archive$" SHA256SUMS | sha256sum -c - &&
  tar xzf "$archive" &&
  install -Dm755 zstrings "$HOME/.local/bin/zstrings"
```

On macOS, use the matching archive, verify with `shasum -a 256`, extract it,
and copy zstrings to a directory on your PATH. Add ~/.local/bin to PATH if needed.

## Automated builds

GitHub Actions tests and packages pushes to main, pull requests and manual runs.
Download the zstrings artifact from a successful run for a preview.
Pushing a tag like v0.1.0 also publishes the five archives and SHA256SUMS to Releases.
To reproduce packaging on Linux with Zig 0.17.1, Bash, tar, zip and sha256sum,
run `bash scripts/package.sh`. Output goes to dist/ by default.

## Build and test

```sh
zig build-exe src/main.zig -femit-bin=zstrings
zig test src/main.zig
sh tests/cli.sh  # Requires a POSIX shell and Perl.
```

Use ./zstrings to run the local executable.

## Example

A binary file may contain readable text between control bytes. This example feeds two strings to zstrings through standard input. The first is too short to pass the default four-character minimum.

```sh
printf 'OK\000Hello, world!\000' | ./zstrings
```

Expected output: one line containing Hello, world!

Lower the minimum to include both strings:

```sh
printf 'OK\000Hello, world!\000' | ./zstrings -n 2
```

Expected output: OK on the first line and Hello, world! on the second.

## Usage

Command: zstrings [-n MIN] [FILE]

- Read one file, or read standard input if FILE is omitted or supplied as a single dash.
- Set the minimum length with -n MIN. MIN must be a positive integer and defaults to 4.
- Write one matching string per line to standard output. Send diagnostics to standard error.
- Exit successfully if no strings match. Return a nonzero status for invalid arguments or I/O errors.

## Scanning rules

Treat input as UTF-8, including ASCII. Count Unicode code points, so a four-letter Cyrillic word meets the default minimum even though it occupies eight bytes in UTF-8.

A control character (U+0000 through U+001F or U+007F through U+009F) or an invalid UTF-8 byte ends the current string. Resume scanning at the next byte. Preserve spaces and emit the last qualifying string at end of input, even without a trailing delimiter.

The result must be independent of read buffer size. A valid UTF-8 sequence can span two reads. To keep memory bounded, buffer only the candidate prefix until it reaches the minimum length, then stream the rest of the string.

## Roadmap

- v0.1.0 — Streaming UTF-8 scanner, file and standard input, configurable minimum length.
- v0.2.0 — UTF-16LE and UTF-16BE, byte offsets from the start of the input.
- v0.3.0 — JSON Lines output and filtering.
- Later — AnyText integration and a C ABI for use from Go.

See [benchmark results and reproduction steps](bench/README.md).
