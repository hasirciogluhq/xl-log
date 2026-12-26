# xl-log

Structured logs for [xlang](https://github.com/hasirciogluhq/xlang): one line for each event, as JSON for a log store or as text for
people.

## Install

```bash
xl pkg add github.com/hasirciogluhq/xl-log
xl pkg install
```

## Usage

```xlang
from "github.com/hasirciogluhq/xl-log" import Format, Level, Logger, Output, child, field, info

local log = Logger(Level.Info, Format.Json, Output.Stdout)
info(&log, "listening", field("port", 8000))

local request = child(&log, field("request_id", &id))       // on every line of `request`
info(&request, "request served", field("path", &path), field("status", 200))
```

```json
{"time":"2026-12-26T03:29:31.123456Z","level":"info","message":"listening","port":8000}
{"time":"2026-12-26T03:29:31.124018Z","level":"info","message":"request served","request_id":"req-1","path":"/v1/logs","status":200}
```

With `Format.Text`:

```text
2026-12-26T03:29:31.123456Z INFO  listening port=8000
2026-12-26T03:29:31.124018Z INFO  request served request_id=req-1 path=/v1/logs status=200
```

[examples/server.xl](examples/server.xl) is a whole program that takes the level and the format from the environment.

| Function | |
|---|---|
| `Logger(level, format, output)` | writes events of `level` and above |
| `debug`, `info`, `warn`, `error` `(&log, message, fields...)` | write one line |
| `logAt(&log, level, message, fields...)` | the same with a level picked at run time |
| `field(key, value)` | a named integer, float, `bool`, `str` or `*String` |
| `child(&log, fields...)` | a logger with the same output whose lines all carry `fields` |
| `log.enabled(level)` | for work that is only needed to fill a field |
| `log.lost()` | how many lines the output did not take |
| `levelOf(&name)`, `formatOf(&name)` | read `debug`, `info`, `warn`, `error` and `json`, `text` from a flag or a variable |

- **Output** is `Output.Stdout`, `Output.Stderr` or `Output.To(writer)` with a `Writer` of the stdlib, such as a `String` in a test. The
  writer must outlive its loggers.
- **Threads** may share a logger. Each line is written whole.
- **Writing** is done when the call returns: there is no buffer to flush and nothing is lost in a crash. A slow reader of the output
  therefore slows the program down.
- **Values** cannot break a line. Quotes and control characters are escaped, and bytes that are not UTF-8 become U+FFFD.
- **Keys** `time`, `level` and `message` belong to the line; a field of that name is written as `_time`, `_level` or `_message`. A key
  that is given twice is written twice.
- **Floats** that JSON cannot hold are written as text: `"nan"`, `"inf"`, `"-inf"`.

## Development

```bash
xl test          # inline tests
test/run.sh      # what CI runs, with the output of the example
```

Releases are made by [release-please](https://github.com/googleapis/release-please) from
[Conventional Commits](https://www.conventionalcommits.org/) on `main`.

## License

Apache 2.0
