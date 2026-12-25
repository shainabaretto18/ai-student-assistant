import 'package:material_ui/material_ui.dart';

import '../services/chat_history_service.dart';

/// Side menu with new chat, favorites and saved chats.
class HistoryDrawer extends StatelessWidget {
  const HistoryDrawer({
    super.key,
    required this.history,
    required this.currentId,
    required this.onNewChat,
    required this.onOpen,
    required this.onCopy,
  });

  final ChatHistoryService history;
  final String? currentId;
  final VoidCallback? onNewChat;
  final void Function(ChatDoc doc)? onOpen;
  final void Function(String text) onCopy;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: StreamBuilder(
          stream: history.changes,
          builder: (context, snapshot) {
            final docs = [...?snapshot.data?.docs]..sort(
                  (a, b) => (b.data()['updated'] as int)
                  .compareTo(a.data()['updated'] as int),
            );
            return ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.add),
                  title: const Text('New chat'),
                  onTap: onNewChat == null
                      ? null
                      : () {
                    Navigator.pop(context);
                    onNewChat!();
                  },
                ),
                ExpansionTile(
                  leading: const Icon(Icons.star),
                  title: const Text('Favorites'),
                  children: [
                    for (final doc in docs)
                      for (final m in doc.data()['messages'] as List<dynamic>)
                        if (m['fav'] == true)
                          ListTile(
                            title: Text(
                              m['text'] as String,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.copy, size: 16),
                            onTap: () => onCopy(m['text'] as String),
                          ),
                  ],
                ),
                const Divider(),
                if (snapshot.hasError)
                  const ListTile(title: Text('Could not load history')),
                for (final doc in docs)
                  ListTile(
                    title: Text(
                      doc.data()['title'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    selected: doc.id == currentId,
                    onTap: onOpen == null
                        ? null
                        : () {
                      Navigator.pop(context);
                      onOpen!(doc);
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}