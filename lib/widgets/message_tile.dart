import 'package:material_ui/material_ui.dart';

import '../models/chat_message.dart';
import 'message_bubble.dart';

/// One message with its time and action buttons.
class MessageTile extends StatelessWidget {
  const MessageTile({
    super.key,
    required this.message,
    required this.time,
    required this.textScale,
    required this.isFavorite,
    required this.onEdit,
    required this.onCopy,
    required this.onFavorite,
  });

  final ChatMessage message;
  final DateTime? time;
  final double textScale;
  final bool isFavorite;
  final VoidCallback? onEdit;
  final VoidCallback onCopy;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: MessageBubble(message: message),
        ),
        if (time != null)
          Text(
            TimeOfDay.fromDateTime(time!).format(context),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        Wrap(
          children: [
            if (message.isUser)
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Edit'),
              )
            else ...[
              TextButton.icon(
                onPressed: onCopy,
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Copy'),
              ),
              TextButton.icon(
                onPressed: onFavorite,
                icon: Icon(
                  isFavorite ? Icons.star : Icons.star_border,
                  size: 16,
                ),
                label: const Text('Favorite'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}