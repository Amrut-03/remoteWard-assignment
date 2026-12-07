import 'package:fieldnote/features/export/domain/csv_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  group('CsvBuilder.escape', () {
    test('leaves plain values alone', () {
      expect(CsvBuilder.escape('Pixel 7'), 'Pixel 7');
    });

    test('quotes values with commas, quotes and newlines (RFC 4180)', () {
      expect(CsvBuilder.escape('a,b'), '"a,b"');
      expect(CsvBuilder.escape('line1\nline2'), '"line1\nline2"');
      expect(CsvBuilder.escape('she said "hi"'), '"she said ""hi"""');
    });

    test('neutralises spreadsheet formulas (CSV injection)', () {
      expect(CsvBuilder.escape('=HYPERLINK("http://evil")'), '"\'=HYPERLINK(""http://evil"")"');
      expect(CsvBuilder.escape('+91 98765'), "'+91 98765");
      expect(CsvBuilder.escape('-1'), "'-1");
      expect(CsvBuilder.escape('@SUM(A1)'), "'@SUM(A1)");
    });
  });

  group('CsvBuilder.build', () {
    test('starts with a BOM and the exact header from the brief', () {
      final csv = CsvBuilder.build([]);
      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(csv.substring(1), 'Device Owner,User Details,Bug/Issue,User Device,Description and Media Links\r\n');
    });

    test('writes one record per entry with every column filled', () {
      final csv = CsvBuilder.build([
        entry(media: [sampleMedia]),
      ]);
      // Multi-line cells are quoted, so a naive split on CRLF still yields header + 1 row.
      final records = csv.substring(1).split('\r\n')..removeLast();
      expect(records, hasLength(2));

      final row = records[1];
      expect(row, contains('Asha Patil\nowner@example.com'));
      expect(row, contains('Name: Priya Sharma'));
      expect(row, contains('[FN-7Q2K9C] Payment screen freezes'));
      expect(row, contains('Severity: High'));
      expect(row, contains('Pixel 7 · Android 14'));
      expect(row, contains('Download/Fieldnote/Media/FN-7Q2K9C/FN-7Q2K9C_01.jpg'));
      expect(row, contains('content://media/external/downloads/42'));
    });

    test('says so when an entry has no media', () {
      expect(CsvBuilder.build([entry()]), contains('Media: none'));
    });

    test('keeps commas and quotes in user text intact', () {
      final csv = CsvBuilder.build([entry(description: 'Clicked "Pay", then, nothing happened at all')]);
      expect(csv, contains('Clicked ""Pay"", then, nothing'));
    });
  });
}
