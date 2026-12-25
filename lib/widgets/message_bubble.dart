import 'package:material_ui/material_ui.dart';
import '../models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width > 760 ? 650 : 320),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 7),
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
          decoration: BoxDecoration(
            color: isUser ? const Color(0xFF1C746F) : const Color(0xFF17263B),
            border: Border.all(color: isUser ? const Color(0xFF329D92) : const Color(0xFF293D56)),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(19), topRight: const Radius.circular(19),
              bottomLeft: Radius.circular(isUser ? 19 : 5),
              bottomRight: Radius.circular(isUser ? 5 : 19),
            ),
          ),
          child: Text(message.text, style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            height: 1.5, color: isUser ? Colors.white : colors.onSurface,
          )),
        ),
      ),
    );
  }
}
