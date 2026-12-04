enum VisitorArea {
  kampala('Kampala', 'Everyday Luganda greetings and courtesy phrases.'),
  kasubi('Kasubi', 'Local heritage and useful Luganda phrases.');

  const VisitorArea(this.label, this.description);

  final String label;
  final String description;
}

class GuideSource {
  const GuideSource(this.title, this.publisher, this.url);

  final String title;
  final String publisher;
  final String url;
}

class GuideEntry {
  const GuideEntry({
    required this.title,
    required this.text,
    required this.source,
  });

  final String title;
  final String text;
  final GuideSource source;
}

enum EvidenceStatus { supported, limited, insufficient }

class GuideAnswer {
  const GuideAnswer(this.status, [this.entry]);

  final EvidenceStatus status;
  final GuideEntry? entry;
}

const _phrasebook = GuideSource(
  'Luganda phrasebook',
  'Wikivoyage contributors · CC BY-SA 4.0',
  'https://en.wikivoyage.org/wiki/Luganda_phrasebook#Basics',
);
const _heritageListing = GuideSource(
  'Tombs of Buganda Kings at Kasubi',
  'UNESCO World Heritage Centre',
  'https://whc.unesco.org/en/list/1022/',
);

const _greetings = GuideEntry(
  title: 'Say hello',
  text: 'In Luganda, “Oli otya?” is a greeting for one person. '
      '“Muli mutya?” can be used for more than one person.',
  source: _phrasebook,
);
const _thanks = GuideEntry(
  title: 'Say thank you',
  text: '“Webale” means “thank you” in Luganda.',
  source: _phrasebook,
);
const _heritage = GuideEntry(
  title: 'Learn about the Kasubi Tombs',
  text: 'The Kasubi Tombs in Kampala are a royal burial site. '
      'Four kings of Buganda are buried in the main building.',
  source: _heritageListing,
);

List<GuideEntry> briefingFor(VisitorArea area) => switch (area) {
  VisitorArea.kampala => const [_greetings, _thanks],
  VisitorArea.kasubi => const [_heritage, _greetings, _thanks],
};

List<String> suggestedQuestionsFor(VisitorArea area) => [
  if (area == VisitorArea.kasubi) 'What are the Kasubi Tombs?',
  'How do I say hello?',
  'How do I say thank you?',
];

GuideAnswer answerVisitorQuestion(VisitorArea area, String question) {
  final normalized = question
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[?.!]+$'), '')
      .trimRight()
      .replaceAll(RegExp(r'\s+'), ' ');
  final entries = briefingFor(area);
  final exactEntry = switch (normalized) {
    'how do i say hello' ||
    'how do i say hello in luganda' ||
    'how do i greet someone' => _greetings,
    'how do i say thank you' ||
    'how do i say thank you in luganda' ||
    'what does webale mean' => _thanks,
    'what are the kasubi tombs' => _heritage,
    _ => null,
  };
  if (exactEntry != null && entries.contains(exactEntry)) {
    return GuideAnswer(EvidenceStatus.supported, exactEntry);
  }

  final related = <GuideEntry>{
    if (RegExp(r'\b(greet\w*|hello|oli otya|muli mutya)\b').hasMatch(normalized))
      _greetings,
    if (RegExp(r'\b(thank you|webale)\b').hasMatch(normalized)) _thanks,
    if (RegExp(r'\bkasubi tombs\b').hasMatch(normalized)) _heritage,
  }.where(entries.contains).firstOrNull;
  if (related != null) {
    return GuideAnswer(EvidenceStatus.limited, related);
  }
  return const GuideAnswer(EvidenceStatus.insufficient);
}
