import 'package:material_ui/material_ui.dart';

class StudyOptions extends StatelessWidget {
  const StudyOptions({super.key, required this.subject, required this.subjects, required this.mode, required this.modes, required this.isLight, required this.textScale, required this.onSubject, required this.onMode, required this.onToggleTheme, required this.onTextScale});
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

  Widget _selector(BuildContext context, IconData icon, String value, List<String> options, ValueChanged<String> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: const Color(0xFF142136), borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFF293D56))),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value, icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          items: [for (final option in options) DropdownMenuItem(value: option, child: Text(option, style: const TextStyle(fontSize: 13)))],
          onChanged: (selected) { if (selected != null) onChanged(selected); },
          hint: Row(children: [Icon(icon, size: 16), const SizedBox(width: 6), Text(value)]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Wrap(
        spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _selector(context, Icons.menu_book_rounded, subject, subjects, onSubject),
          _selector(context, Icons.tune_rounded, mode, modes, onMode),
          IconButton(tooltip: isLight ? 'Dark theme' : 'Light theme', onPressed: onToggleTheme, icon: Icon(isLight ? Icons.dark_mode_rounded : Icons.light_mode_rounded)),
          IconButton(tooltip: 'Smaller text', onPressed: textScale > .8 ? () => onTextScale(textScale - .2) : null, icon: const Icon(Icons.text_decrease_rounded)),
          IconButton(tooltip: 'Larger text', onPressed: textScale < 1.6 ? () => onTextScale(textScale + .2) : null, icon: const Icon(Icons.text_increase_rounded)),
        ],
      ),
    );
  }
}
