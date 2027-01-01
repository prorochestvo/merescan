/// Opens [uri]; returns false when it could not be opened.
typedef UriLauncher = Future<bool> Function(Uri uri);

final privacyPolicyUri = Uri.parse(
  'https://merescan.seilbekskindirov.dev/privacy.html',
);
final helpUri = Uri.parse('https://merescan.seilbekskindirov.dev/help.html');
final feedbackUri = Uri.parse(
  'https://merescan.seilbekskindirov.dev/help.html#h-contact',
);

const privacyPolicyLabel = 'Privacy Policy';
const helpLabel = 'Help';
const feedbackLabel = 'Send feedback';
