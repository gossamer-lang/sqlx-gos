#!/bin/sh
# Formatting and lint over the library and the integration project.
#
#   ./quick-check.sh          report only
#   ./quick-check.sh --fix    rewrite what `gos fmt` and `gos lint --fix` can
set -e
cd "$(dirname "$0")"
GOS=${GOS:-gos}
export GOS
./tools/check-toolchain.sh

status=0
for dir in . tests/integration; do
    if [ "${1:-}" = "--fix" ]; then
        (cd "$dir" && "$GOS" fmt . && "$GOS" lint --fix .) || status=1
    else
        (cd "$dir" && "$GOS" fmt --check . && "$GOS" lint .) || status=1
    fi
done
exit $status
