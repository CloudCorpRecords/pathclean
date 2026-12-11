# BUILD - pathclean (Shell)

Date: 2026-12-10. Status: built and tested locally; publish record is
in the GitHub release for v0.1.0.

## What it does

PATH list cleaner: drops empties, duplicates, relative and missing entries with a per-entry verdict table.

Fleet shape: one bash script, CLI + MCP stdio server over the same
logic (tool: path_clean). jq is a declared dependency for mcp mode
only. No network access, read-only, LC_ALL=C deterministic ordering.
Bash 3.2 compatible core where practical (no associative arrays, no
mapfile); awk code avoids gawk-only extensions.

## Gates

- bash -n pathclean: clean. bash -n test/run_tests.sh: clean.
- shellcheck: not installed on the build machine, so not run.
- bash test/run_tests.sh: 15 checks, ALL TESTS PASSED, including an
  exact-match fixture report and an MCP initialize, tools/list, and
  tools/call round-trip over stdio.
- CLI smoke run against the fixture before publishing.

## Files

- pathclean - the tool (single bash script, executable)
- test/run_tests.sh and test/fixtures/ - asserted fixture tests
- README.md, LICENSE (MIT), server.json (io.github.CloudCorpRecords/pathclean)
- BUILD.md - this record
