import 'package:material_ui/material_ui.dart';

/// Question text box and send button.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: const InputDecoration(
                  hintText: 'Ask a study question...',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: isLoading ? 'Stop' : 'Send',
              onPressed: isLoading ? onStop : onSend,
              icon: Icon(isLoading ? Icons.stop_rounded : Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}