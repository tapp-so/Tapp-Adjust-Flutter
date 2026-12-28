import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android logs exclude channel arguments, tokens and SDK payloads', () {
    final source = File(
      'android/src/main/kotlin/com/tapp/so/adjust/ComTappSoAdjustPlugin.kt',
    ).readAsStringSync();

    // Only method names and the enabled flag may appear in literal messages.
    final logging = RegExp(r'\b(?:Log\s*\.\s*\w+|print(?:ln)?)\s*\(');
    final safeLog = RegExp(r'^Log\.\w+\(TAG, "[^"$]*"\)$');
    for (final match in logging.allMatches(source)) {
      final line = source.substring(match.start).split('\n').first.trimRight();
      final message = line
          .replaceAll(r'${call.method}', '')
          .replaceAll(RegExp(r'\$isEnabled\b'), '');
      expect(message, matches(safeLog), reason: line);
      expect(
        message,
        isNot(matches(RegExp('token|signature', caseSensitive: false))),
      );
    }
  });
}
