import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

typedef ChatDoc = QueryDocumentSnapshot<Map<String, dynamic>>;

/// Saves, loads and deletes the signed-in student's chats.
class ChatHistoryService {
  final _chats = FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('chats');

  late final Stream<QuerySnapshot<Map<String, dynamic>>> changes =
  _chats.snapshots();

  String newId() => _chats.doc().id;

  Future<void> save(String id, List<Map<String, dynamic>> messages) =>
      _chats.doc(id).set({
        'title': messages.first['text'],
        'updated': DateTime.now().millisecondsSinceEpoch,
        'messages': messages,
      });

  Future<void> delete(String id) => _chats.doc(id).delete();
}