import 'package:material_ui/material_ui.dart';

class ChatComposer extends StatelessWidget {
  const ChatComposer({super.key, required this.controller, required this.isLoading, required this.onSend, required this.onStop});
  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 5, 7, 5),
          decoration: BoxDecoration(
            color: const Color(0xFF142136),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF2B4059)),
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 7))],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Padding(padding: EdgeInsets.fromLTRB(8, 12, 8, 12), child: Icon(Icons.edit_note_rounded, color: Color(0xFF48D6C5))),
              Expanded(
                child: TextField(
                  controller: controller, minLines: 1, maxLines: 5,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    hintText: 'Ask studGPT anything about your studies...',
                    filled: false, border: InputBorder.none, enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: const Color(0xFF48D6C5), foregroundColor: const Color(0xFF06211F)),
                  tooltip: isLoading ? 'Stop response' : 'Send message',
                  onPressed: isLoading ? onStop : onSend,
                  icon: Icon(isLoading ? Icons.stop_rounded : Icons.arrow_upward_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
