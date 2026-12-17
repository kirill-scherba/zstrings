// Go reference for the zstrings v0.1 scanner.
package main

import (
	"bufio"
	"fmt"
	"io"
	"os"
	"strconv"
	"strings"
	"unicode/utf8"
)

func scan(input io.Reader, output io.Writer, n int) error {
	r := bufio.NewReaderSize(input, 16384)
	w := bufio.NewWriterSize(output, 16384)
	prefix := make([]byte, 0, 4*n)
	count := 0
	for {
		c, size, err := r.ReadRune()
		if err != nil && err != io.EOF {
			return err
		}
		if err == io.EOF || (c == utf8.RuneError && size == 1) || c < 32 || (c >= 127 && c <= 159) {
			if count == n {
				if e := w.WriteByte('\n'); e != nil {
					return e
				}
			}
			if err == io.EOF {
				return w.Flush()
			}
			count = 0
			prefix = prefix[:0]
			continue
		}
		if count == n {
			if _, e := w.WriteRune(c); e != nil {
				return e
			}
			continue
		}
		prefix = utf8.AppendRune(prefix, c)
		count++
		if count == n {
			if _, e := w.Write(prefix); e != nil {
				return e
			}
		}
	}
}
func run(args []string) error {
	n := 4
	if len(args) > 0 && args[0] == "-n" {
		if len(args) < 2 {
			return fmt.Errorf("missing minimum")
		}
		v, e := strconv.ParseUint(args[1], 10, strconv.IntSize-3)
		if e != nil || v == 0 {
			return fmt.Errorf("invalid minimum")
		}
		n = int(v)
		args = args[2:]
	}
	f := os.Stdin
	if len(args) > 1 {
		return fmt.Errorf("too many arguments")
	}
	if len(args) == 1 && args[0] != "-" {
		if strings.HasPrefix(args[0], "-") {
			return fmt.Errorf("unknown option")
		}
		file, e := os.Open(args[0])
		if e != nil {
			return e
		}
		defer file.Close()
		f = file
	}
	return scan(f, os.Stdout, n)
}
func main() {
	if err := run(os.Args[1:]); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
