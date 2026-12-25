import 'package:material_ui/material_ui.dart';

/// Welcome message with suggested questions.
class SuggestionsView extends StatelessWidget {
  const SuggestionsView({super.key, required this.onSelected});

  final ValueChanged<String> onSelected;

  static const _questions = [
    'Explain machine learning with an example',
    'Help me make a study plan for my exams',
    'Give me 5 quiz questions on computer networks',
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.chat_bubble_outline_rounded, size: 64),
            const SizedBox(height: 16),
            Text(
              'How can I help you learn today?',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final question in _questions)
                  OutlinedButton(
                    onPressed: () => onSelected(question),
                    child: Text(question, textAlign: TextAlign.center),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}