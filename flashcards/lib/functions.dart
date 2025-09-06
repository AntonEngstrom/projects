import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

List<List<dynamic>> currentStack = [];

final FirebaseAuth _auth = FirebaseAuth.instance;
final String uid = _auth.currentUser!.uid;
final db = FirebaseFirestore.instance.collection("users").doc(uid);
final Map spaces = {1:3, 3:9, 9:27, 27:81, 81:273, 273:819};
final Map spacesInverse = {3:1, 9:3, 27:9, 81:27, 273:81, 819:273};

List<dynamic> getNextCard() {
  return currentStack.removeLast();
}

Future<void> addCard(String front, String back) async {
  final String currId = DateTime.now().toString();
  db.collection("flashcards").doc(currId).set({"front": front, "back": back, "date": DateTime.now(), "span": 1 });
  currentStack.add([front, back, 1, currId]);
  print("card added!, ${currentStack.length}");
}



