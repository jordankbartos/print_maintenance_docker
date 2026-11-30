#!/bin/sh
# Send the color test page to the EcoTank over IPP to keep the nozzles wet.
# Retries a few times, then alerts via ntfy (failure-only) before giving up.
set -eu

uri="${PRINTER_URI:-ipp://192.168.1.246/ipp/print}"
page="${TESTPAGE_PATH:-/opt/print/colortest.jpg}"
testfile="${TESTFILE_PATH:-/opt/print/print-job.test}"
attempts="${RETRIES:-3}"
delay="${RETRY_DELAY_SECONDS:-300}"

i=1
while [ "$i" -le "$attempts" ]; do
    if ipptool -t -f "$page" "$uri" "$testfile"; then
        exit 0
    fi
    if [ "$i" -lt "$attempts" ]; then
        sleep "$delay"
    fi
    i=$((i + 1))
done

# All attempts failed — notify and exit non-zero so the scheduler logs it too.
if [ -n "${NTFY_URL:-}" ]; then
    curl -sS -o /dev/null \
        -H "Priority: high" \
        -H "Title: Print maintenance failed" \
        -d "EcoTank print failed after $attempts attempts" \
        "$NTFY_URL/${NTFY_TOPIC:-home-alerts}" || true
fi
exit 1
