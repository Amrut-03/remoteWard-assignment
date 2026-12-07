import '../../../core/utils/formatters.dart';
import '../../feedback/domain/entities/feedback_entry.dart';

/// Builds the export CSV in the format the brief asks for:
///
/// | Device Owner | User Details | Bug/Issue | User Device | Description and Media Links |
///
/// Each logical column holds several facts, put on separate lines inside one
/// quoted cell. Excel, Numbers and Google Sheets all show that as a multi-line
/// cell.
///
/// Follows RFC 4180: CRLF line endings, fields with a comma, quote or newline are
/// quoted, and inner quotes are doubled. A UTF-8 BOM is added so Excel on
/// Windows reads non-ASCII names correctly instead of as mojibake.
abstract final class CsvBuilder {
  static const header = ['Device Owner', 'User Details', 'Bug/Issue', 'User Device', 'Description and Media Links'];

  static const _bom = '\uFEFF';

  static String build(List<FeedbackEntry> entries) {
    final buffer = StringBuffer(_bom)..write(_row(header));
    for (final e in entries) {
      buffer.write(_row(_cells(e)));
    }
    return buffer.toString();
  }

  static List<String> _cells(FeedbackEntry e) {
    final media = e.media.isEmpty
        ? 'Media: none'
        : ['Media (${e.media.length}):', for (final m in e.media) '- ${m.relativePath} (${m.uri})'].join('\n');

    return [
      '${e.ownerName}\n${e.ownerEmail}',
      'Name: ${e.reporter.name}\nEmail: ${e.reporter.email}\nPhone: ${e.reporter.phone}',
      '[${e.reference}] ${e.title}\n'
          'Type: ${e.category.label} | Severity: ${e.severity.label}\n'
          'Reported: ${Formatters.dateTime(e.createdAt)}',
      e.deviceSummary,
      '${e.description}\n\n$media',
    ];
  }

  static String _row(List<String> cells) => '${cells.map(escape).join(',')}\r\n';

  /// Exposed for tests.
  static String escape(String raw) {
    // Spreadsheet apps run cells that start with = + - @ as formulas ("CSV
    // injection"). A reporter could type `=HYPERLINK(...)` as their name, so
    // those cells get a leading apostrophe to force plain text.
    final safe = RegExp(r'^[=+\-@\t\r]').hasMatch(raw) ? "'$raw" : raw;
    final needsQuotes = safe.contains(RegExp(r'[",\r\n]')) || safe.startsWith(' ') || safe.endsWith(' ');
    return needsQuotes ? '"${safe.replaceAll('"', '""')}"' : safe;
  }
}
