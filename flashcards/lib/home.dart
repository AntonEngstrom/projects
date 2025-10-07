
import 'package:flashcards/cards.dart';

import 'flashcard.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'card_stack.dart';
import 'package:provider/provider.dart';

final random = math.Random();
bool thereAreCards = false;


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _frontField = TextEditingController();
  final _backField = TextEditingController();


  void clearFields() {
    _frontField.clear(); 
    _backField.clear();
  }

  void createCard() {
    var cardstack = context.read<CardStack>();
    if (_backField.text.isNotEmpty && _frontField.text.isNotEmpty) {
      cardstack.addCard(_frontField.text, _backField.text);
      clearFields();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Consumer<CardStack>(
                builder: (context, cardstack, child) => Center(child: Text("Cards left: ${cardstack.length}", style: TextStyle(fontSize: 40),),)
              ),
              Consumer<CardStack>(
                builder: (context, cardstack, child) {
                  FactCard card = cardstack.topCard;
                  String front = card.front;
                  String back = card.back;
                  return cardstack.isNotEmpty ? Flashcard(front: front, back: back) : SizedBox(width: 300, height: 300, 
                    child: Card(
                      color: Colors.grey,
                      child: Center(
                        child: Text(style: TextStyle(color: Colors.black), "No cards left!")),
                    ),
                  );
                }, 
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(onTap: () {
                    var cardstack = context.read<CardStack>();
                    cardstack.correct();
                  }, child: Icon(Icons.check, color: Colors.green, size: 80.0)),
                  SizedBox(width: 100, height: 100,),
                  GestureDetector(onTap: () {
                    var cardstack = context.read<CardStack>();
                    cardstack.inCorrect();
                  }, child: Icon(Icons.clear, color: Colors.red, size: 80)),
                ]
              ),
              TextFormField(
                    controller: _frontField,
                    decoration: InputDecoration(
                    labelText: 'Skriv framsida',
                    border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Vänligen skriv något';
                      }
                      return null;
                    },
                    ),
              TextFormField(
                    controller: _backField,
                    decoration: InputDecoration(
                    labelText: 'Skriv baksida',
                    border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Vänligen skriv henne';
                      }
                      return null;
                    },
                    ),
              ElevatedButton(onPressed: createCard, child: Icon(Icons.add)),
            ],
          ),
        ),
      ),
    );
  } 
}
