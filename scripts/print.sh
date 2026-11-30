#!/bin/sh
# Send the color test page to the EcoTank over IPP to keep the nozzles wet.
# Retries a few times, then verifies the printer has paper/ink; alerts via ntfy
# (failure-only) on any problem.
set -eu

uri="${PRINTER_URI:-ipp://192.168.1.246/ipp/print}"
page="${TESTPAGE_PATH:-/opt/print/colortest.jpg}"
testfile="${TESTFILE_PATH:-/opt/print/print-job.test}"
attrsfile="${ATTRS_TEST_PATH:-/opt/print/get-attrs.test}"
attempts="${RETRIES:-3}"
delay="${RETRY_DELAY_SECONDS:-300}"
check_delay="${STATE_CHECK_DELAY_SECONDS:-30}"

alert() {
    # $1 = title, $2 = message
    if [ -n "${NTFY_URL:-}" ]; then
        curl -sS -o /dev/null \
            -H "Priority: high" \
            -H "Title: $1" \
            -d "$2" \
            "$NTFY_URL/${NTFY_TOPIC:-home-alerts}" || true
    fi
}

# 1. Submit the print job, retrying for transient network failures.
i=1
while [ "$i" -le "$attempts" ]; do
    if ipptool -t -f "$page" "$uri" "$testfile"; then
        break
    fi
    if [ "$i" -eq "$attempts" ]; then
        alert "Print maintenance failed" "EcoTank print failed after $attempts attempts"
        exit 1
    fi
    sleep "$delay"
    i=$((i + 1))
done

# 2. Give the printer time to attempt feeding, then check paper/ink state.
sleep "$check_delay"
state=$(ipptool -t -v "$uri" "$attrsfile" 2>&1 || true)
printf '%s\n' "$state" | grep -i "printer-state-reasons" || true
if printf '%s' "$state" | grep -qiE "media-needed|media-empty|media-low|marker-supply-empty|marker-supply-low"; then
    alert "Printer supply problem" "EcoTank is out of paper or ink"
    exit 1
fi

exit 0
