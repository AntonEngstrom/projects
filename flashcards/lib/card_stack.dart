import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;
import 'cards.dart';


class CardStack with ChangeNotifier{
  final random = math.Random();
  final List<FactCard> _stack = [];
  late DocumentReference<Map<String, dynamic>> db;
  final Map spaces = {1:3, 3:9, 9:27, 27:81, 81:273, 273:819};
  final Map spacesInverse = {3:1, 9:3, 27:9, 81:27, 273:81, 819:273, 1:0};

  CardStack({
    DocumentReference<Map<String, dynamic>>? db,
  }) : db = db ??
      FirebaseFirestore.instance
          .collection("users")
          .doc(FirebaseAuth.instance.currentUser!.uid);

  List<FactCard> get stack => _stack;
  FactCard get topCard => _stack.last;
  int get length => _stack.length;
  bool get isNotEmpty => _stack.isNotEmpty;

  Future<void> initializeStack() async {
    await db.collection("flashcards").where("date", isLessThan: DateTime.now()).get().then((snapshot) {
      for(var document in snapshot.docs) {
        FactCard card = FactCard.fromMap(document.data(), document.id);
        _stack.add(card);
      }
      _stack.shuffle();
    });
    notifyListeners();
  }

  Future<void> saveCard(FactCard card) async {
    await db.collection("flashcards").doc(card.id).set(card.toMap());
  }

  Future<void> addCard(String front, String back) async {
    String cardId = DateTime.now().toString();
    Map<String, dynamic> cardInfo = {'front': front, 'back': back, 'date': DateTime.now(), 'span': 1};
    FactCard card = FactCard.fromMap(cardInfo, cardId);
    int placement = random.nextInt(_stack.length + 1);
    saveCard(card);
    _stack.insert(placement, card);
    notifyListeners();
  }

  void removeTopCard() {
    _stack.removeLast();
  }

  void processTopCard(Map spaces) {
    if (_stack.isEmpty) return;

    final card = topCard;
    FactCard updatedCard = card.copyWith(
      date: card.date.add(Duration(days:card.span)),
      span: spaces[card.span]
    );

    saveCard(updatedCard);
    removeTopCard();
  }

  void correct() {
    processTopCard(spaces);
    notifyListeners();
  }

  void inCorrect() {
    if (topCard.span == 1) {
      _stack.shuffle();
    }
    else {
      processTopCard(spacesInverse);
    }
    notifyListeners();
  }
}