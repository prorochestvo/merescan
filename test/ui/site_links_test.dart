import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:merescan/ui/site_links.dart';

void main() {
  test('site links use HTTPS on the product site', () {
    for (final uri in [privacyPolicyUri, helpUri, feedbackUri]) {
      expect(uri.scheme, 'https');
      expect(uri.host, 'merescan.seilbekskindirov.dev');
    }
  });

  test('the linked site pages and feedback section exist', () {
    for (final uri in [privacyPolicyUri, helpUri, feedbackUri]) {
      expect(File('site${uri.path}').existsSync(), isTrue, reason: '$uri');
    }
    final page = File('site${feedbackUri.path}').readAsStringSync();
    expect(feedbackUri.fragment, isNotEmpty);
    expect(page, contains('id="${feedbackUri.fragment}"'));
  });
}
