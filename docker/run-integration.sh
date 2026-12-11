#!/bin/sh
# Start chronyd, wait until it is ready, then run pytest inside the test image.
# Used by ci.yml, release.yml, docker-compose.test.yml and the documented local
# commands. Arguments are passed to pytest; with none, the whole suite runs.
set -eu

if [ "$#" -eq 0 ]; then
  set -- tests/ -v --tb=short
fi
exec start-chronyd.sh pytest "$@"
