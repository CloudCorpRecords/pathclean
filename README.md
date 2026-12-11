# pathclean

A PATH list cleaner. Dedupe a colon-separated list, drop entries
that are not existing directories, flag relative entries, and print the
cleaned list plus a per-entry verdict table. One bash script, no build
step, read-only: it prints, it never changes your shell.

## CLI

```
$ pathclean '/tmp:/no/such/dir:/tmp'
cleaned: /tmp
kept: 1
dropped: 2
entries:
  keep: /tmp
  drop missing: /no/such/dir
  drop duplicate: /tmp
```

With no argument it cleans `$PATH`. Empty entries drop because they
mean the current directory. Duplicates are detected after trimming
trailing slashes, first appearance order is preserved, unexpanded
`~` entries count as relative. `--no-check` skips the directory
existence check (useful for another machine's PATH), and
`--keep-relative` keeps relative entries while still labelling them.

## MCP

`pathclean mcp` serves `path_clean` over stdio, taking `list`
(defaults to the server's PATH), `check`, and `keep_relative`. MCP
mode requires jq; CLI mode needs only bash.

Part of the CloudCorpRecords fleet: the same script works as a CLI and
as an MCP server, over the same logic.

## Tests

```
bash test/run_tests.sh
```

Fixture-driven with asserted exact output, 15 checks, including a
full MCP round-trip (initialize, tools/list, tools/call).

## License

MIT
