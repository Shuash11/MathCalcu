// Enforceable check (LEARNINGS iter01, applied at iter10 refill):
// staggered card-entry animations must use cancelable Timers cancelled in
// dispose — never Future.delayed, whose timer outlives the screen and trips
// flutter_test's pending-timer invariant (5 HEAD failures, iter01/B007).
// Source-scan precedent: test/version_metadata_test.dart.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('picker/step screens contain no Future.delayed stagger timers', () {
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      final name = file.path.split(RegExp(r'[/\\]')).last;
      final isPicker = name.contains('picker');
      final isSteps = name.contains('_steps.dart');
      if (!isPicker && !isSteps) continue;
      final codeLines = file.readAsLinesSync().where(
        (line) => !line.trimLeft().startsWith('//'),
      );
      if (codeLines.any((line) => line.contains('Future.delayed('))) {
        offenders.add(file.path);
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Stagger timers must be cancelable Timers cancelled in dispose '
          '(finals_picker idiom); Future.delayed leaks past dispose: $offenders',
    );
  });
}
