/// أدوات معالجة النص العربي: البحث وتقسيم نص القصة.
library;

final _marks = RegExp('[\u064B-\u0652\u0670\u0640]');

/// يوحّد أشكال الحروف حتى يجد البحث "الأنبا" عند كتابة "الانبا" مثلًا.
String normalizeArabic(String text) => text
    .replaceAll(_marks, '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ئ', 'ي')
    .replaceAll('ؤ', 'و')
    .replaceAll('ة', 'ه')
    .toLowerCase()
    .trim();

class StoryPart {
  final String? heading;
  final String body;
  const StoryPart({this.heading, required this.body});
}

const _maxHeading = 70;
final _cross = RegExp('[✞✠]');

/// النص المخزَّن: "@" تفصل الفصول و"^" سطر جديد، والعنوان يأتي أول الفصل
/// متبوعًا بـ "^" أو "✞" أو بمسافات طويلة.
List<StoryPart> parseStory(String story) {
  final parts = <StoryPart>[];
  for (final raw in story.split('@')) {
    final text = raw.trim();
    if (text.isEmpty) continue;

    String? heading;
    var body = text;
    final end = RegExp(r'\^|(?<=\S\s*)[✞✠]|\s{6,}').firstMatch(text);
    if (end != null && end.start > 0 && end.start <= _maxHeading) {
      final candidate = _clean(text.substring(0, end.start));
      final rest = _clean(text.substring(end.end));
      if (candidate.isNotEmpty && rest.isNotEmpty) {
        heading = candidate;
        body = text.substring(end.end);
      }
    }
    body = _clean(body);
    if (body.isNotEmpty) parts.add(StoryPart(heading: heading, body: body));
  }
  return parts;
}

String _clean(String text) => text
    .replaceAll(_cross, ' ')
    .replaceAll(RegExp('\u0640{2,}'), '') // تطويل زائد: ســــيرة ← سيرة
    .split(RegExp(r'[\^\n]'))
    .map((line) => line.replaceAll(RegExp(r'\s+'), ' ').trim())
    .where((line) => line.isNotEmpty)
    .join('\n\n');
