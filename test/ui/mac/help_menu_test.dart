import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:merescan/ui/site_links.dart';

void main() {
  test('Help menu items call the matching site link actions', () {
    final xib = File('macos/Runner/Base.lproj/MainMenu.xib').readAsStringSync();
    final helpMenu = RegExp(
      r'<menu key="submenu" title="Help" systemMenu="help"[^>]*>([\s\S]*?)</menu>',
    ).firstMatch(xib);
    expect(helpMenu, isNotNull);
    final menuText = helpMenu!.group(1)!;
    final itemPattern = RegExp(
      r'<menuItem\b([^>]*title="([^"]+)"[^>]*)>([\s\S]*?)</menuItem>',
    );
    final itemActions = <String, String>{};
    final itemAttributes = <String, String>{};
    final itemBlocks = <String, String>{};
    for (final match in itemPattern.allMatches(menuText)) {
      final title = match.group(2)!;
      final block = match.group(3)!;
      final action = RegExp(
        r'<action selector="([^"]+)"',
      ).firstMatch(block)?.group(1);
      if (action != null) {
        itemActions[title] = action;
        itemAttributes[title] = match.group(1)!;
        itemBlocks[title] = block;
      }
    }

    final swift = File('macos/Runner/AppDelegate.swift').readAsStringSync();
    final actionUrls = <String, Uri>{};
    for (final match in RegExp(
      r'@IBAction func (\w+)\(_ sender: Any\?\) \{([\s\S]*?)\n  \}',
    ).allMatches(swift)) {
      final action = '${match.group(1)!}:';
      final url = RegExp(
        r'URL\(string: "([^"]+)"\)!',
      ).firstMatch(match.group(2)!)?.group(1);
      if (url != null) actionUrls[action] = Uri.parse(url);
    }

    final expected = {
      'MereScan Help': helpUri,
      privacyPolicyLabel: privacyPolicyUri,
      'Send Feedback': feedbackUri,
    };
    for (final entry in expected.entries) {
      final action = itemActions[entry.key];
      expect(action, isNotNull, reason: '${entry.key} has an action');
      expect(actionUrls[action], entry.value, reason: entry.key);
      expect(
        itemBlocks[entry.key],
        contains('target="Voe-Tx-rLC"'),
        reason: '${entry.key} targets AppDelegate',
      );
    }

    final helpAttributes = itemAttributes['MereScan Help']!;
    expect(helpAttributes, contains('keyEquivalent="?"'));
    final helpBlock = itemPattern
        .allMatches(menuText)
        .firstWhere((match) => match.group(2) == 'MereScan Help')
        .group(3)!;
    expect(
      helpBlock,
      matches(
        RegExp(
          r'<modifierMask key="keyEquivalentModifierMask"[^>]*command="YES"',
        ),
      ),
    );
  });
}
