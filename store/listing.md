# MereScan 1.0: App Store listing (macOS and iOS)

All text is English (U.S.). Character counts are in the last section.
Screenshots: `store/screenshots/` (see `tool/render_store_screenshots.dart`).

## Name

MereScan

(App display name: `CFBundleDisplayName` is `MereScan` in `ios/Runner/Info.plist`; the
macOS `PRODUCT_NAME` is `MereScan`.)

## Subtitle

Free network document scanner

## Promotional text

Scan documents from WS-Scan network scanners on your local network. Free, no ads, no account, and nothing leaves your device.

## Description

MereScan scans documents from network scanners on your local network. It is free. It has no ads, no account and no server.

The app talks to your scanner directly, over your Wi-Fi or Ethernet network, with the WSD (WS-Scan) protocol. Many network scanners and multifunction devices support it. Your scanner must be on the same local network as your Mac, iPhone or iPad.

Find your scanner
- Discovery with Bonjour and WS-Discovery lists the scanners on your network.
- Add a scanner by address: an IP address, a host name, host:port or a full URL.
- Save more than one scanner, rename them, and switch between them.

Scan
- Choose color or gray, and the resolution that your scanner offers.
- Run a preview scan before you scan the page.
- Scan one page after another into one document.
- Adjust brightness and contrast.
- Rotate, reorder or delete pages before you save.

Save and share
- Save the document as PDF, PNG or JPEG.
- Set the JPEG quality and the file name.
- On iPhone and iPad, send the file with the share sheet. On Mac, choose a folder in the save dialog.

HTTPS scanners
- The app connects to scanners that use HTTPS, also with a self-signed certificate.
- You compare the SHA-256 fingerprint of the certificate with the one of your scanner, and you trust it once.
- The app remembers that certificate for that scanner. It warns you if the certificate changes.

Privacy
- No data is collected. There is no analytics and no advertising.
- Scans go from the scanner to your device. They are not sent to anyone else.
- The only permission the app asks for is access to your local network, to reach the scanner.

Support and privacy policy: https://merescan.seilbekskindirov.dev/

Note: MereScan works with scanners that support WSD (WS-Scan). It does not print.

## Keywords

scanner,scan,wsd,ws-scan,pdf,network,wifi,document,bonjour,mfp,jpeg,png,lan,multifunction,offline

## Category

Primary: Utilities

## URLs

- Support URL: https://merescan.seilbekskindirov.dev/
- Privacy Policy URL: https://merescan.seilbekskindirov.dev/privacy.html
- Marketing URL: not set.

## Copyright

2027 Seilbek

## Age rating (questionnaire)

All content questions: None.

- Cartoon or fantasy violence, realistic violence, prolonged graphic or sadistic realistic violence: None
- Sexual content or nudity, profanity or crude humor, mature or suggestive themes: None
- Horror or fear themes: None
- Alcohol, tobacco or drug use or references: None
- Simulated gambling, contests, medical or treatment information: None
- Unrestricted web access: No. User-generated content: No. Messaging: No. Advertising: No.
- Expected rating: 4+

## App Privacy

Data Not Collected. The app has no analytics, no advertising, no account and no server, and it
contains no third-party SDK that collects data. Select "No, we do not collect data from this app".

## Export compliance

`ITSAppUsesNonExemptEncryption` is `false` in `ios/Runner/Info.plist` and in
`macos/Runner/Info.plist` (confirmed). The app uses only the encryption of the operating
system (HTTPS to the scanner, SHA-256 for the certificate fingerprint). Answer: the app uses
no non-exempt encryption. No export compliance document is needed.

## App Review notes

MereScan scans documents from a network scanner. It talks only to a scanner on the local
network of the device. It has no server, no account and no login. There is no sign-in
screen, no in-app purchase and no advertising.

You do not have a WSD (WS-Scan) network scanner, so you cannot scan a page in a review.
Please use the demo video to see the full scan flow.
Demo video: <URL>

What the app needs: a network scanner or multifunction device that supports WSD (WS-Scan),
on the same Wi-Fi or Ethernet network as the device. The app does not print.

What you can check without a scanner:

1. Open the app. On iPhone and iPad, the first screen shows "No scanner yet" and an "Add
   Scanner" button. On Mac, the sidebar shows "No saved scanners." and "Find Scanners…".
2. Local network permission: tap "Add Scanner" (on Mac, click "Find Scanners…").
   The Scanners page opens and starts a search. iOS shows the system prompt with this text: "MereScan connects to your
   scanner on the local network to scan documents."
   If you tap "Don't Allow", the app shows a card that explains how to allow it in Settings.
3. Find Scanners: the search uses Bonjour and WS-Discovery. Without a scanner on the
   network, the "On This Network" list stays empty. Tap "Search Again" to repeat it.
4. Add by Address: type an address, for example 192.0.2.10, and tap "Add". The app saves
   the scanner and tries to connect. With no scanner at that address, the status shows
   that the scanner is not reachable. This is expected.

HTTPS scanners: when a scanner uses a self-signed certificate, the app shows its SHA-256
fingerprint and asks the user to trust it once. The app remembers the certificate and warns
if it changes. The app uses no other network service.

Data: the app collects no data and sends no data to any server. Scanned pages stay in the
temporary folder of the app until the user saves or shares them, or starts a new document.

Privacy Policy, Help and Send feedback links: on iPhone and iPad, tap the gear button to
open Settings; on Mac, use the Help menu or the links at the bottom of the right-hand panel.

Contact for questions: https://merescan.seilbekskindirov.dev/

## Screenshots

| Folder | Device size | Files |
|---|---|---|
| `store/screenshots/ios-6.9/` | iPhone 6.9", 1320 x 2868 px | 01-scanners, 02-scanned-page, 03-export, 04-scan-settings |
| `store/screenshots/ipad-13/` | iPad 13", 2064 x 2752 px | the same four |
| `store/screenshots/macos/` | Mac, 2880 x 1800 px | 01-scan, 02-scanners, 03-trust-certificate |

The images show fake data only (Office Scanner, 192.0.2.x, a made-up fingerprint) and a
synthetic page.

## Character counts

| Field | Characters | Limit |
|---|---|---|
| Name | 8 | 30 |
| Subtitle | 29 | 30 |
| Promotional text | 125 | 170 |
| Description | 1776 | 4000 |
| Keywords | 97 | 100 |
| App Review notes | 2179 | 4000 |
