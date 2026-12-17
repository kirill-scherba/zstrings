# zstrings status

Last updated 2026-12-17. Target v0.1.0. Design stage.

## Confirmed

- The repository README describes the planned CLI, examples, scanning rules, and roadmap.
- The AnyText collection supports reading and writing Markdown in the repository. A previous round trip dropped fenced code blocks.
- The project memory bank is in docs. No Zig build or test results have been verified in this handoff.

## Next task

Inspect the working tree for concurrent changes and record the Zig version available to the team. Implement the streaming UTF-8 scanner with in-memory tests, then connect it to file input and stdin. The current AnyText connection does not expose a build command. Record local or CI test results when available.

## Acceptance checks still pending

- With OK, a NUL byte, and Hello, world! at EOF, the default emits only the second string. With -n 2 both strings appear on separate lines.
- A four-code-point Cyrillic word passes the default threshold. A three-code-point word fails even when longer than four bytes.
- Compare a single chunk against every split point and one-byte chunks, including a four-byte character, malformed UTF-8, and a truncated sequence at EOF.
- Check empty input, repeated delimiters, preserved spaces, and a long run larger than the read buffer.
- Check identical output from stdin and a file. Verify nonzero status and stderr for invalid MIN and unreadable input.
