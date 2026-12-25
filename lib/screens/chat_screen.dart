import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../services/chat_history_service.dart';
import '../widgets/chat_composer.dart';
import '../widgets/history_drawer.dart';
import '../widgets/message_tile.dart';
import '../widgets/study_options.dart';
import '../widgets/suggestions_view.dart';

/// Displays the current conversation and the message composer.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.onSignOut,
  });

  final VoidCallback onSignOut;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

// Keeps messages and request state in memory until the screen is closed.
class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _aiService = AiService();
  bool _isLoading = false;
  StreamSubscription<String>? _reply;
  Completer<void>? _replyDone;
  bool _stopped = false;

  ThemeData get _theme => _light
      ? ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8C7BFF)),
  )
      : Theme.of(context);

  ChatMessage _newMessage(String text, {required bool isUser}) {
    final message = ChatMessage(text: text, isUser: isUser);
    _times[message] = DateTime.now();
    return message;
  }

  @override
  void dispose() {
    _reply?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  static const _subjects = [
    'General',
    'Engineering (General)',
    'Computer Science',
    'Artificial Intelligence & Machine Learning',
    'Information Science & Technology',
    'Data Science',
    'Electronics & Communication',
    'Electrical & Electronics',
    'Mechanical Engineering',
    'Civil Engineering',
    'Mathematics',
    'Physics',
    'Chemistry',
    'Programming',
    'DBMS & SQL',
    'Data Structures & Algorithms',
    'Computer Networks',
    'Operating Systems',
    'Software Engineering',
    'Exam Preparation',
    'Assignments & Lab Programs',
    'Projects & Research',
    'Placements & Career',
    'Communication Skills',
  ];
  static const _modes = {
    'Explain': 'Explain the answer clearly with an example.',
    'Quiz': 'Quiz the student on the topic of the message. Ask one question '
        'at a time unless a number of questions is requested.',
    'Summarize': 'Answer the message briefly, in a few points.',
  };

  String _subject = 'General';
  String _mode = 'Explain';
  String? _error;
  bool _searching = false;
  String _query = '';

  bool _light = false;
  double _textScale = 1;
  final Map<ChatMessage, DateTime> _times = {};

  // Chat history, stored in Firestore under the signed-in email.
  String? _chatId;
  final _historyService = ChatHistoryService();
  final Set<ChatMessage> _favorites = {};
  Future<void> _saveChat() async {
    if (_messages.isEmpty) return;
    final id = _chatId ??= _historyService.newId();
    try {
      await _historyService.save(id, [
        for (final m in _messages)
          {
            'text': m.text,
            'isUser': m.isUser,
            'fav': _favorites.contains(m),
            'time': _times[m]?.millisecondsSinceEpoch,
          },
      ]).timeout(const Duration(seconds: 10));
    } catch (_) {
      _showSnackBar('Could not save history. Check your connection.');
    }
  }

  // Returns to the main page with an empty chat.
  void _newChat() {
    _closeSearch();
    setState(() {
      _chatId = null;
      _messages.clear();
      _error = null;
    });
  }

  void _openChat(String id, Map<String, dynamic> data) {
    _newChat();
    setState(() {
      _chatId = id;
      for (final item in data['messages'] as List<dynamic>) {
        final message = ChatMessage(
          text: item['text'] as String,
          isUser: item['isUser'] as bool,
        );
        final time = item['time'] as int?;
        if (time != null) {
          _times[message] = DateTime.fromMillisecondsSinceEpoch(time);
        }
        if (item['fav'] == true) _favorites.add(message);
        _messages.add(message);
      }
    });
    _scrollToBottom();
  }

  // Adds the typed question and requests an answer.
  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;
    _controller.clear();
    _closeSearch();
    _messages.add(_newMessage(text, isUser: true));
    await _requestReply();
  }

  // Answers the last question. Retry reuses it, so no duplicate is added.
  Future<void> _requestReply() async {
    // A retry replaces the unfinished answer from the failed attempt.
    if (!_messages.last.isUser) _messages.removeLast();
    final question = _messages.last.text;
    final earlier = _messages.sublist(0, _messages.length - 1);
    final recent = earlier.skip(earlier.length > 6 ? earlier.length - 6 : 0);
    // Tasks 9 and 10: the subject and mode go with every request.
    final context = [
      for (final message in recent)
        {
          'role': message.isUser ? 'user' : 'assistant',
          'content': message.text,
        },
    ];

    setState(() {
      _isLoading = true;
      _stopped = false;
      _error = null;
    });
    // Saved at once, so the question is kept even if no answer arrives.
    _saveChat();
    _scrollToBottom();

    ChatMessage? partial;
    try {
      var answer = '';
      final subjectGuidance = _subject == 'General'
          ? 'You are STUDGPT, an academic assistant for college and university '
          'students, with special support for engineering degree students. '
          'Keep every answer focused on student academics and college life: '
          'engineering subjects and branches, semester topics, VTU-style '
          'exam preparation, syllabus-based explanations, assignments, '
          'lab programs, practicals, viva questions, notes, diagrams, '
          'projects, research-paper basics, internships, placements, '
          'resume preparation, and technical interview practice. Cover '
          'branches such as CSE, ISE, AI/ML, Data Science, ECE, EEE, '
          'Mechanical and Civil, as well as common degree subjects. '
          'Give clear, accurate, student-friendly answers with examples. '
          'For exam questions, provide structured, exam-ready answers; '
          'for code, provide runnable code and explain the important parts. '
          'If the question lacks a subject, semester, language, or syllabus '
          'needed for accuracy, ask only for the missing detail. Do not '
          'invent university-specific rules or syllabus content. If a '
          'request is unrelated to education, college, or career development, '
          'briefly explain that STUDGPT is focused on student support and '
          'guide the student back to an academic or career-related question.'
          : 'Keep the answer focused on the selected subject: $_subject. '
          'Do not drift into unrelated subjects. If the question clearly '
          'belongs to another subject, answer only the part needed to '
          'explain the requested topic and mention the subject mismatch.';
      final chunks = _aiService.streamMessage(
        '$question\n\n'
            '(STUDGPT guidance: $subjectGuidance '
            'Response style: ${_modes[_mode]} '
            'Answer the exact question first. Use the selected study mode.)',
        context: context,
      );
      final done = Completer<void>();
      _replyDone = done;
      _reply = chunks.listen(
            (chunk) {
          if (!mounted) return;
          answer += chunk;
          setState(() {
            if (partial != null) _messages.remove(partial);
            partial = _newMessage(answer.replaceAll('**', ''), isUser: false);
            _messages.add(partial!);
          });
          _scrollToBottom();
        },
        onError: done.completeError,
        onDone: done.complete,
        cancelOnError: true,
      );
      await done.future;
      if (!mounted) return;
      if (_stopped) {
        setState(() => _error = 'Response stopped.');
      } else if (answer.isEmpty) {
        throw const AiException('Empty response');
      }
    } on AiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
              () => _error = 'Could not reach the AI. Check your connection.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        if (partial != null) _saveChat();
      }
      _scrollToBottom();
    }
  }

  // Stops the answer and keeps the text already received.
  void _stopReply() {
    final done = _replyDone;
    if (done == null || done.isCompleted) return;
    _stopped = true;
    _reply?.cancel();
    done.complete();
  }

  // Task 8: changes a sent question and asks again from that point.
  Future<void> _edit(int index) async {
    var draft = _messages[index].text;
    final updated = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Theme(
          data: _theme,
          child: AlertDialog(
            title: const Text('Edit question'),
            content: TextFormField(
              initialValue: draft,
              autofocus: true,
              minLines: 1,
              maxLines: 5,
              onChanged: (value) => draft = value,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, draft.trim()),
                child: const Text('Send'),
              ),
            ],
          )),
    );
    if (updated == null || updated.isEmpty || !mounted || _isLoading) return;
    _closeSearch();
    _messages[index] = _newMessage(updated, isUser: true);
    _messages.removeRange(index + 1, _messages.length);
    await _requestReply();
  }

  // Task 12: hides the search field and restores the full conversation.
  void _closeSearch() {
    setState(() {
      _searching = false;
      _query = '';
    });
  }

  // Task 3: asks for confirmation before removing all messages.
  Future<void> _clearChat() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Theme(
          data: _theme,
          child: AlertDialog(
            title: const Text('Clear conversation?'),
            content: const Text('This chat will be deleted from your history.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Clear'),
              ),
            ],
          )),
    );
    if (confirmed == true && mounted) {
      _closeSearch();
      setState(() {
        _messages.clear();
        _error = null;
      });
      final id = _chatId;
      _chatId = null;
      if (id == null) return;
      try {
        await _historyService.delete(id).timeout(const Duration(seconds: 10));
      } catch (_) {
        _showSnackBar('Could not delete the saved chat.');
      }
    }
  }

  // Task 4: copies an AI response and confirms it.
  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    _showSnackBar('Response copied');
  }

  // Shows a short notice when the screen is still visible.
  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Scrolls to the newest message after the updated list is laid out.
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Builds the chat screen with its message list and composer.
  @override
  Widget build(BuildContext context) {
    return Theme(
        data: _theme,
        child: Scaffold(
          drawer: HistoryDrawer(
            history: _historyService,
            currentId: _chatId,
            onNewChat: _isLoading ? null : _newChat,
            onOpen: _isLoading ? null : (doc) => _openChat(doc.id, doc.data()),
            onCopy: _copy,
          ),
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: Color(0xFF48D6C5), size: 25),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('studGPT', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 2)),
                    Text('AI STUDENT ASSISTANT', style: TextStyle(fontSize: 9, letterSpacing: 1.4, color: Color(0xFF8FA2BA))),
                  ],
                ),
              ],
            ),
            centerTitle: false,
            actions: [
              IconButton(
                tooltip: 'New chat',
                onPressed: _isLoading ? null : _newChat,
                icon: const Icon(Icons.add_comment_outlined),
              ),
              IconButton(
                tooltip: _searching ? 'Close search' : 'Search',
                onPressed: _searching
                    ? _closeSearch
                    : () => setState(() => _searching = true),
                icon: Icon(_searching ? Icons.close : Icons.search),
              ),
              IconButton(
                tooltip: 'Clear conversation',
                onPressed: _messages.isEmpty || _isLoading ? null : _clearChat,
                icon: const Icon(Icons.delete_outline),
              ),
              IconButton(
                tooltip: 'Sign out',
                onPressed: widget.onSignOut,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                children: [
                  if (_searching)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: TextField(
                        autofocus: true,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: const InputDecoration(
                          hintText: 'Search this conversation...',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ),
                  Expanded(child: _buildMessages()),
                  StudyOptions(
                    subject: _subject,
                    subjects: _subjects,
                    mode: _mode,
                    modes: _modes.keys.toList(),
                    isLight: _light,
                    textScale: _textScale,
                    onSubject: (value) => setState(() => _subject = value),
                    onMode: (value) => setState(() => _mode = value),
                    onToggleTheme: () => setState(() => _light = !_light),
                    onTextScale: (value) => setState(() => _textScale = value),
                  ),
                  ChatComposer(
                    controller: _controller,
                    isLoading: _isLoading,
                    onSend: _sendMessage,
                    onStop: _stopReply,
                  ),
                ],
              ),
            ),
          ),
        ));
  }

  // Displays messages, search results, the loading row or an error.
  Widget _buildMessages() {
    if (_messages.isEmpty) {
      return SuggestionsView(
        onSelected: (question) => _controller.text = question,
      );
    }
    final query = _query.trim().toLowerCase();
    final visible = [
      for (var i = 0; i < _messages.length; i++)
        if (_messages[i].text.toLowerCase().contains(query)) i,
    ];
    if (visible.isEmpty) return const Center(child: Text('No matches'));
    final showStatus = query.isEmpty && (_isLoading || _error != null);

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      itemCount: visible.length + (showStatus ? 1 : 0),
      itemBuilder: (context, position) {
        if (position == visible.length) return _buildStatus();
        final index = visible[position];
        final message = _messages[index];
        return MessageTile(
          message: message,
          time: _times[message],
          textScale: _textScale,
          isFavorite: _favorites.contains(message),
          onEdit: _isLoading ? null : () => _edit(index),
          onCopy: () => _copy(message.text),
          onFavorite: _isLoading ? null : () => _toggleFavorite(message),
        );
      },
    );
  }

  // Task 11: adds or removes a favorite answer.
  void _toggleFavorite(ChatMessage message) {
    setState(() {
      if (!_favorites.remove(message)) _favorites.add(message);
    });
    _saveChat();
  }

  // Tasks 7 and 8: thinking indicator, or the error with a retry button.
  Widget _buildStatus() {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(width: 12),
            Text(_messages.last.isUser
                ? 'Assistant is thinking...'
                : 'Assistant is responding...'),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            _error ?? '',
            style: TextStyle(color: _theme.colorScheme.error),
          ),
          OutlinedButton.icon(
            onPressed: _requestReply,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}