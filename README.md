# print-maintenance

Weekly automated print job for the Epson ET-8550 EcoTank to keep the ink jets
from drying out. Runs in a single Docker container on the Raspberry Pi 5,
scheduled with [supercronic](https://github.com/aptible/supercronic).

## How it works

- A full-color test page (`scripts/colortest.jpg`) exercises every ink channel
  (cyan, magenta, yellow, black, plus the red/green/blue secondary bands and a
  grayscale ramp for the Photo Black and Gray channels).
- Once a week (Monday 09:00 local) the container sends the page to the printer
  over IPP using `ipptool`, with `document-format=image/jpeg`. The ET-8550 does
  **not** accept PDF over IPP; JPEG is the simplest supported format.
- No CUPS daemon, no printer driver — just the tiny `ipptool` client.

## Printer

- Model: EPSON ET-8550 Series
- Static IP: `192.168.1.246`
- IPP endpoint: `ipp://192.168.1.246/ipp/print`

## Setup

```sh
cp .env.example .env        # adjust TZ / PRINTER_URI if needed
docker compose up -d --build
```

The first build compiles the image (alpine + `ipptool` + `supercronic`).

## Manual test

Print one page now, without waiting for the schedule:

```sh
docker compose exec print-maintenance /usr/local/bin/print.sh
```

## Schedule

`config/crontab` — standard cron syntax. Default: `0 9 * * 1` (Monday 09:00).
`TZ` is honored from the environment.

## Regenerating the test page

`scripts/make_testpage.sh` rebuilds `scripts/colortest.jpg` (requires
ImageMagick). Commit the regenerated JPEG; the image copies it at build time.
