import 'package:material_ui/material_ui.dart';

class SuggestionsView extends StatelessWidget {
  const SuggestionsView({super.key, required this.onSelected});
  final ValueChanged<String> onSelected;

  static const _questions = [
    ('Explain machine learning with an example', Icons.auto_graph_rounded),
    ('Help me make a study plan for my exams', Icons.calendar_month_rounded),
    ('Give me 5 quiz questions on computer networks', Icons.quiz_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(color: const Color(0xFF48D6C5).withValues(alpha: .12), borderRadius: BorderRadius.circular(18)),
                child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF48D6C5), size: 28),
              ),
              const SizedBox(height: 22),
              const Text('Your ideas,', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, height: 1.1)),
              const Text('one smart answer away.', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF48D6C5), height: 1.2)),
              const SizedBox(height: 12),
              Text('Ask questions, revise concepts, or prepare for your next exam with studGPT.', style: TextStyle(color: colors.onSurfaceVariant, height: 1.5, fontSize: 15)),
              const SizedBox(height: 28),
              Text('TRY ASKING', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11, letterSpacing: 1.8, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              for (final item in _questions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: const Color(0xFF142136), borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => onSelected(item.$1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        child: Row(children: [
                          Icon(item.$2, color: const Color(0xFF48D6C5)),
                          const SizedBox(width: 14),
                          Expanded(child: Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w500))),
                          Icon(Icons.arrow_outward_rounded, size: 17, color: colors.onSurfaceVariant),
                        ]),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
