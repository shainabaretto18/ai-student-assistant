

import 'package:cloud_firestore/cloud_firestore.dart';

class LoginService {
  LoginService({FirebaseFirestore ? firestore})
  :_firestore=firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  Future<bool> signIn(String email, String password) async{
    final validUser = await _firestore
        .collection('students')
        .where('email',isEqualTo: email)
        .where('password', isEqualTo: password)
        .limit(1)
        .get(const GetOptions(source:  Source.server));
    return validUser.docs.isNotEmpty;

  }
}