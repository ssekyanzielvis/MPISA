import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'visitor_guide.dart';

void main() => runApp(const MpisaApp());

class MpisaApp extends StatelessWidget {
  const MpisaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MPISA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF174B41)),
        scaffoldBackgroundColor: const Color(0xFFF8F5ED),
        useMaterial3: true,
      ),
      home: const VisitorHome(),
    );
  }
}

class VisitorHome extends StatefulWidget {
  const VisitorHome({super.key});

  @override
  State<VisitorHome> createState() => _VisitorHomeState();
}

class _VisitorHomeState extends State<VisitorHome> {
  final _question = TextEditingController();
  VisitorArea _area = VisitorArea.kampala;
  GuideAnswer? _answer;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  void _selectArea(VisitorArea area) {
    if (_area == area) return;
    _question.clear();
    setState(() {
      _area = area;
      _answer = null;
    });
  }

  void _submitQuestion() {
    final question = _question.text.trim();
    if (question.isEmpty) return;

    setState(() => _answer = answerVisitorQuestion(_area, question));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final answer = _answer;
    return Scaffold(
      appBar: AppBar(title: const Text('MPISA')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF174B41),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Visitor Mode',
                            style: text.labelLarge?.copyWith(
                              color: const Color(0xFFC9E3D3),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Explore ${_area.label}',
                            style: text.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _area.description,
                            style: text.bodyLarge?.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  DropdownButtonFormField<VisitorArea>(
                    initialValue: _area,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Choose an area',
                      prefixIcon: Icon(Icons.place_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final area in VisitorArea.values)
                        DropdownMenuItem(value: area, child: Text(area.label)),
                    ],
                    onChanged: (area) {
                      if (area != null) _selectArea(area);
                    },
                  ),
                  const SizedBox(height: 24),
                  Text('Area briefing', style: text.titleLarge),
                  const SizedBox(height: 6),
                  for (final entry in briefingFor(_area))
                    _GuideCard(entry: entry),
                  const SizedBox(height: 24),
                  Text('Ask about this area', style: text.titleLarge),
                  const SizedBox(height: 6),
                  const Text(
                    'Answers use the sources in this app. Try a suggested '
                    'question or write your own.',
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final question in suggestedQuestionsFor(_area))
                        ActionChip(
                          label: Text(question),
                          onPressed: () {
                            _question.text = question;
                            _submitQuestion();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _question,
                    maxLength: 280,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _submitQuestion(),
                    decoration: const InputDecoration(
                      labelText: 'Your question',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  FilledButton(
                    onPressed: _submitQuestion,
                    child: const Text('Ask MPISA'),
                  ),
                  if (answer != null) ...[
                    const SizedBox(height: 14),
                    _AnswerCard(answer: answer),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.entry});

  final GuideEntry entry;

  @override
  Widget build(BuildContext context) {
    final source = entry.source;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.title, style: text.titleMedium),
            const SizedBox(height: 6),
            Text(entry.text),
            const SizedBox(height: 8),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              title: Text('Source: ${source.title}'),
              children: [
                Text(source.publisher),
                SelectableText(source.url),
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: source.url));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Source link copied')),
                    );
                  },
                  icon: const Icon(Icons.content_copy),
                  label: const Text('Copy source link'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.answer});

  final GuideAnswer answer;

  @override
  Widget build(BuildContext context) {
    final entry = answer.entry;
    final (heading, detail) = switch (answer.status) {
      EvidenceStatus.supported => (
        'Supported guidance',
        'From the sources available for this area.',
      ),
      EvidenceStatus.limited => (
        'Limited evidence',
        'The available sources do not answer the full question. '
            'This related source may help.',
      ),
      EvidenceStatus.insufficient => (
        'Insufficient evidence',
        'The available sources do not answer this question for the selected area.',
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(heading, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(detail),
          if (entry != null) _GuideCard(entry: entry),
        ],
      ),
    );
  }
}
