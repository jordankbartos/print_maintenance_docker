#!/bin/sh
# Send the color test page to the EcoTank over IPP to keep the nozzles wet.
set -eu

uri="${PRINTER_URI:-ipp://192.168.1.246/ipp/print}"
page="${TESTPAGE_PATH:-/opt/print/colortest.jpg}"
testfile="${TESTFILE_PATH:-/opt/print/print-job.test}"

# -t prints a pass/fail report; ipptool exits non-zero on failure so the
# scheduler surfaces failed jobs in the logs.
ipptool -t -f "$page" "$uri" "$testfile"
