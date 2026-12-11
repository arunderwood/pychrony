#!/bin/sh
# Start chronyd inside the test image, wait until it is ready, then exec the
# given command (if any). run-integration.sh uses it to run pytest; the
# compose dev-shell uses it to open a shell.
set -eu

chronyd

# chronyd answers commands before it has resolved its server name, and
# the source list changes as the name resolves. Tests that
# walk the source list race that growth, so wait until no source has an
# unresolved address. chronyc also fails until the command socket is up.
# The 40s limit covers one failed DNS lookup: chronyd retries unresolved
# names 28s after its first attempt.
i=0
until chronyc -n activity 2>/dev/null | grep -q "^0 sources with unknown address"; do
  i=$((i + 1))
  if [ "$i" -ge 80 ]; then
    echo "chronyd sources not resolved after 40s"
    chronyc -n activity
    exit 1
  fi
  sleep 0.5
done
echo "chronyd sources resolved after $i polls"

if [ "$#" -gt 0 ]; then
  exec "$@"
fi
