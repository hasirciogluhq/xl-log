#!/usr/bin/env bash
# The inline tests at -O0 and -O2, then what examples/server.xl prints, as JSON and as text, with the times taken out.
set -u
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0

xl pkg install || exit 1
for opt in -O0 -O2; do
  echo "== xl test $opt"
  xl test "$opt" || fail=1
done
xl build examples/server.xl -o "$work/server.exe" || exit 1
for format in json text; do
  LOG_FORMAT=$format LOG_LEVEL=debug "$work/server.exe" |
    sed -E 's/[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}\.[0-9]{6}Z/TIME/' >"$work/$format.out"
  if diff --strip-trailing-cr "test/server.$format.out" "$work/$format.out"; then echo "ok   [server $format]"; else echo "FAIL [server $format]"; fail=1; fi
done
exit $fail
