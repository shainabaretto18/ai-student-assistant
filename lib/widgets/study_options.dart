import 'package:material_ui/material_ui.dart';

/// Subject, study mode, theme and font size controls.
class StudyOptions extends StatelessWidget {
  const StudyOptions({
    super.key,
    required this.subject,
    required this.subjects,
    required this.mode,
    required this.modes,
    required this.isLight,
    required this.textScale,
    required this.onSubject,
    required this.onMode,
    required this.onToggleTheme,
    required this.onTextScale,
  });

  final String subject;
  final List<String> subjects;
  final String mode;
  final List<String> modes;
  final bool isLight;
  final double textScale;
  final ValueChanged<String> onSubject;
  final ValueChanged<String> onMode;
  final VoidCallback onToggleTheme;
  final ValueChanged<double> onTextScale;

  Widget _dropdown(
      String value,
      List<String> options,
      ValueChanged<String> onChanged,
      ) {
    return DropdownButton<String>(
      value: value,
      items: [
        for (final option in options)
          DropdownMenuItem(value: option, child: Text(option)),
      ],
      onChanged: (selected) => onChanged(selected!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 16,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          IconButton(
            tooltip: isLight ? 'Dark theme' : 'Light theme',
            onPressed: onToggleTheme,
            icon: Icon(isLight ? Icons.dark_mode : Icons.light_mode),
          ),
          IconButton(
            tooltip: 'Smaller text',
            onPressed:
            textScale > 0.8 ? () => onTextScale(textScale - 0.2) : null,
            icon: const Icon(Icons.text_decrease),
          ),
          IconButton(
            tooltip: 'Larger text',
            onPressed:
            textScale < 1.6 ? () => onTextScale(textScale + 0.2) : null,
            icon: const Icon(Icons.text_increase),
          ),
          _dropdown(subject, subjects, onSubject),
          _dropdown(mode, modes, onMode),
        ],
      ),
    );
  }
}