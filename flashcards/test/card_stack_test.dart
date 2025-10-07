import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flashcards/card_stack.dart';
import 'package:flashcards/cards.dart';
import 'package:mocktail/mocktail.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 🔧 Mockklasser för Firebase
class MockFirebaseAuth extends Mock implements FirebaseAuth {}
class MockUser extends Mock implements User {}
class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}
class MockCollectionReference extends Mock implements CollectionReference<Map<String, dynamic>> {}
class MockDocumentReference extends Mock implements DocumentReference<Map<String, dynamic>> {}
class MockQuerySnapshot extends Mock implements QuerySnapshot<Map<String, dynamic>> {}
class MockQueryDocumentSnapshot extends Mock implements QueryDocumentSnapshot<Map<String, dynamic>> {}

void main() {
  // 🔁 Variabler som används i flera tester
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  late MockFirebaseFirestore mockFirestore;
  late MockCollectionReference mockCollection;
  late MockDocumentReference mockDoc;

  setUp(() {
    // 🧼 Skapa nya mockar inför varje test
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    mockFirestore = MockFirebaseFirestore();
    mockCollection = MockCollectionReference();
    mockDoc = MockDocumentReference();

    // 🔁 Mocka Firebase-logik
    when(() => mockAuth.currentUser).thenReturn(mockUser);
    when(() => mockUser.uid).thenReturn('test_uid');
    when(() => mockFirestore.collection('users')).thenReturn(mockCollection);
    when(() => mockCollection.doc('test_uid')).thenReturn(mockDoc);
    when(() => mockDoc.collection('flashcards')).thenReturn(mockCollection);
    when(() => mockCollection.doc(any())).thenReturn(mockDoc);
    when(() => mockDoc.set(any())).thenAnswer((_) async {});
  });

  group('CardStack', () {
    test('addCard should insert a card', () async {
      final cardStack = CardStack(db: mockDoc);
      int amount = 10;

      for (int i = 0; i < amount-2; i++) {
        await cardStack.addCard('Vad är Flutter?', 'Ett UI-ramverk från Google');
      }
      await cardStack.addCard('2', '9');
      await cardStack.addCard('3', '5');

      expect(cardStack.length, amount);
      expect(cardStack.topCard.front, 'Vad är Flutter?');
      expect(cardStack.topCard.back, 'Ett UI-ramverk från Google');

      // ✅ Kontrollera att kortet sparades
      verify(() => mockDoc.set(any())).called(amount);
      for (var card in cardStack.stack) {
        print('Kort: ${card.front} → ${card.back}, span: ${card.span}');
      }

    });

    test('initializeStack should load cards from Firestore', () async {
      final mockCollection = MockCollectionReference();
      final mockQuery = MockCollectionReference();
      final mockQuerySnapshot = MockQuerySnapshot();
      final mockDoc1 = MockQueryDocumentSnapshot();
      final mockDoc2 = MockQueryDocumentSnapshot();

      // Mocka Firestore-kedjan
      when(() => mockDoc1.data()).thenReturn({
        'front': 'Vad är Dart?',
        'back': 'Ett programmeringsspråk från Google',
        'date': DateTime.now().subtract(Duration(days: 1)),
        'span': 1,
      });
      when(() => mockDoc1.id).thenReturn('card1');

      when(() => mockDoc2.data()).thenReturn({
        'front': 'Vad är Flutter?',
        'back': 'Ett UI-ramverk från Google',
        'date': DateTime.now().add(Duration(days: 2)),
        'span': 3,
      });
      when(() => mockDoc2.id).thenReturn('card2');

      when(() => mockQuerySnapshot.docs).thenReturn([mockDoc1, mockDoc2]);

      when(() => mockCollection.where("date", isLessThan: any<DateTime>(named: "isLessThan")))
          .thenReturn(mockQuery);
      when(() => mockQuery.get()).thenAnswer((_) async => mockQuerySnapshot);

      final mockDocRef = MockDocumentReference();
      when(() => mockDocRef.collection("flashcards")).thenReturn(mockCollection);

      final cardStack = CardStack(db: mockDocRef);

      await cardStack.initializeStack();

      expect(cardStack.length, 2);
      expect(cardStack.topCard.front, isNotEmpty);
    });
  });
}
