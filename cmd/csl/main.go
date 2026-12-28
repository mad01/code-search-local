package main

import (
	"fmt"
	"os"

	"github.com/mad01/code-search-local/v2/internal/cli"
)

func main() {
	if err := cli.Execute(); err != nil {
		fmt.Fprintf(os.Stderr, "csl: %s\n", err)
		os.Exit(1)
	}
}
