# zstrings design

## v0.1.0 contract

The command is zstrings [-n MIN] [FILE]. An omitted file or a single dash selects stdin. MIN is a positive integer and defaults to 4. Count Unicode code points, including spaces, without normalization. Preserve original UTF-8 bytes.

Control code points U+0000 through U+001F and U+007F through U+009F end a run. Invalid UTF-8 ends a run too. Consume one invalid byte and reconsider the next byte so a malformed prefix cannot swallow valid text.

Write one qualifying run per line to stdout. Report errors to stderr in English. No matches is success. Invalid arguments and I/O failures require a nonzero exit status.

## Streaming implementation

The CLI opens the input and supplies byte chunks to a scanner. The scanner accepts a writer and exposes feed and finish operations. This separation lets tests vary chunk boundaries without involving the filesystem.

- Carry at most three bytes of an incomplete UTF-8 sequence into the next chunk.
- Buffer the candidate until it reaches MIN code points. Emit the prefix once, then stream subsequent valid bytes directly.
- At a delimiter, append a newline only for a run already emitted. Discard shorter candidates and reset.
- At EOF, treat any incomplete sequence as invalid and finish the last run exactly once.

Memory grows with MIN and the I/O buffers, independently of file size and run length. Guard size calculations against overflow and handle allocation failure. The CLI rejects values above maxInt(usize) divided by four. The prefix allocation also depends on available memory.

## Deferred features

The roadmap places UTF-16 and zero-based byte offsets in v0.2.0, followed by JSON Lines and filtering in v0.3.0. AnyText integration and a C ABI for Go are later goals.
