package main

import "code.knabel.dev/go-lang/template/cmd/template/cmds"

func main() {
	if err := cmds.Execute(); err != nil {
		panic(err)
	}
}
