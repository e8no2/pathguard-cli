# pathguard-cli

PATH Guard audits a PATH string, removes duplicate entries, and reports directories that do not exist. It prints a clean export line or a CSV report.

## Quick start

```sh
git clone https://github.com/e8no2/pathguard-cli.git
cd pathguard-cli
./pathguard.sh --path "$PATH"
```

Strict mode is useful in profile checks:

```sh
./pathguard.sh --strict --path "$PATH"
```

## Flags

| Flag | Argument | Default | Purpose |
| --- | --- | --- | --- |
| `--path` | colon-separated string | current `PATH` | Path value to audit |
| `--format` | `text` or `csv` | `text` | Report layout |
| `--snippet` | none | off | Print only a deduplicated export line |
| `--strict` | none | off | Exit 1 when any directory is missing |
| `--help` | none | off | Show usage |
| `--version` | none | off | Print version |

Exit codes: `0` clean or report produced, `1` missing entries under `--strict`, `2` usage error.

## Sample output

```text
$ ./pathguard.sh --path "/usr/bin:/usr/bin:/opt/tool/bin:/usr/local/bin"
PATH entries: 4
Unique entries: 3
Missing entries: 1
Missing:
  /opt/tool/bin
Export:
export PATH="/usr/bin:/opt/tool/bin:/usr/local/bin"
```

CSV mode is intended for spreadsheets and audit exports:

```sh
./pathguard.sh --path "$PATH" --format csv
```

```csv
status,entry
ok,"/usr/bin"
duplicate,"/usr/bin"
missing,"/opt/tool/bin"
```

## Profile entry

The `profile.snippet` file shows a minimal shell function for `~/.profile`. Install the script somewhere on PATH, then call it from the profile:

```sh
export PATH="$HOME/.local/bin:$PATH"
```

## Tests

```sh
./tests/run_tests.sh
```

The tests cover deduplication order, missing-directory detection, CSV quoting, and strict exit codes. The script uses only bash builtins and common coreutils.
