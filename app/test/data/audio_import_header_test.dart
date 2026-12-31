import 'package:flutter_test/flutter_test.dart';

import 'audio_import_header_cases.dart';

void main() {
  test(
    'header diagnostics preserve strict preflight admission',
    verifyAudioImportHeaders,
  );
}
