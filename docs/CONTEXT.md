# zstrings project context

zstrings is a small Zig command-line tool for recovering readable text from binary files. The first intended downstream use is fallback text extraction in AnyText when a dedicated format reader is unavailable. Extracted strings are candidates for indexing and can include noise.

## Starting a task

Read CONTEXT.md for goals and conventions, DESIGN.md for behavioral decisions, and STATUS.md for current work and verification. Check README.md for the public CLI contract and inspect the current working tree before editing. The AnyText index can omit source files.

## Project conventions

- Write documentation, code comments, help, and diagnostics in English. Preserve the original language of extracted text.
- Keep the scanner independent of paths and terminal output so it can later serve other callers.
- Target a standalone executable for Linux, Windows, and macOS. Verify each target before claiming support.
- The AnyText collection zstrings points to the repository root. Document conversion can strip code blocks. Use byte-preserving transfers for source and patches and verify the resulting files.

## Maintaining project memory

Update STATUS.md after a task with the outcome, checks actually run, blockers, and next step. Update DESIGN.md when a decision changes and record why. Update CONTEXT.md when goals or conventions change. Keep the README aligned with user-visible behavior.
