# MereScan

MereScan is a cross-platform app that scans documents from network scanners over WSD
(WS-Scan). It talks to the scanner directly on your local network. It needs no vendor
driver, no cloud service, and no account.

Many older network multifunction printers expose scanning only through WSD. Their eSCL
(AirScan) support is partial or missing, so macOS Image Capture and iOS do not see the
scanner. Vendor apps often drop support for these models.

Website: <https://merescan.seilbekskindirov.dev/>. The
[help page](https://merescan.seilbekskindirov.dev/help.html) shows how to find a scanner,
scan, and save a document.

## Platforms

| Platform | Status |
|---|---|
| macOS | Mac App Store release in preparation |
| iPhone and iPad | App Store release in preparation |
| Android | Internal preview only |
| Windows, Linux | Planned |

The [website](https://merescan.seilbekskindirov.dev/#download) shows the current status and
the download links when a release is available.

## Compatible scanners

MereScan works with network scanners and multifunction printers that implement WSD
(WS-Scan). The first test device is an HP LaserJet Pro MFP M125nw. Scanners that already
work with AirScan do not need this app.

## Privacy

- MereScan connects only to scanners on your local network.
- It has no server, no account, no analytics, and no advertising.
- Scanned documents stay on your device. A scan is held in local temporary storage until you
  export or discard it. You choose where to export it.
- No data leaves your device except the requests to your scanner.
- The app asks for local network access to find and reach scanners.

See the [privacy policy](https://merescan.seilbekskindirov.dev/privacy.html).

## Build from source

See [docs/development.md](docs/development.md).

## Support

Write to <support@seilbekskindirov.dev> or open an issue in
[GitHub Issues](https://github.com/prorochestvo/merescan/issues). Do not post serial numbers
or network names.

## License

MIT. See [LICENSE](LICENSE).
