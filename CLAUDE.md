# xl-log

Structured logging for the xlang programming language.

## Commits

- Never add `Co-Authored-By` trailers or any AI attribution to commits, pull requests, tags or release notes unless explicitly asked.
- Write short [Conventional Commits](https://www.conventionalcommits.org/) (`feat: ...`, `fix: ...`) that say what changed.
- release-please makes the releases from them; never edit `CHANGELOG.md` or `.release-please-manifest.json`, or push a version tag, by hand.

## Layout

- `src/logger.xl` decides what is written, `src/line.xl` knows the text of a line, `src/output.xl` writes whole lines under a lock.
- Every line is valid UTF-8 and, as JSON, valid JSON, whatever the fields hold. `src/line.xl` tests it with every byte.
- The functions that log are free functions, because a method cannot take a parameter pack (E0736).

## Development

```sh
xl test          # inline tests
test/run.sh      # what CI runs, with the output of examples/server.xl
```
