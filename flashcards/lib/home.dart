
import 'flashcard.dart';
import 'package:flutter/material.dart';
import 'functions.dart';
import 'dart:math' as math;

late String front;
late String back;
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

  late int currentCardSpan; 
  int completedCards = 0;
  late String currentCardId;
  late int _cardsInStack;

  void showNextCard() { 
    //print("shocw next card ${currentStack.length}");
    if (currentStack.isNotEmpty) {
     List<dynamic> curr = getNextCard();
      front = curr[0];
      back = curr[1];
      currentCardSpan = curr[2];
      currentCardId = curr[3];
      thereAreCards = true;
  }
    else {
      thereAreCards = false;
    }
  }

  void correct() {
    DateTime cardDate = DateTime.now().add(Duration(days: currentCardSpan));
    Map<String, dynamic> currentCard = {"front": front, "back": back, "span": spaces[currentCardSpan], "date": cardDate};
    db.collection("flashcards").doc(currentCardId).set(currentCard);
    setState(() {
      showNextCard();
      thereAreCards ? _cardsInStack = currentStack.length + 1 : _cardsInStack = 0;
    });
  }

  void wrong() {
    DateTime cardDate = DateTime.now().add(Duration(days: currentCardSpan));
    Map<String, dynamic> currentCard = {"front": front, "back": back, "span": currentCardSpan, "date": cardDate};
    db.collection("flashcards").doc(currentCardId).set(currentCard);
    setState(() {
      showNextCard();
      if (DateTime.now().isAfter(cardDate)) {currentStack.insert(random.nextInt(currentStack.length), [front, back, 1, currentCardId]);}
      else {thereAreCards ? _cardsInStack = currentStack.length + 1 : _cardsInStack = 0;}   
    });
  }

  void clearFields() {
    _frontField.clear(); 
    _backField.clear();
  }

  void getText() {
    front = _frontField.text;
    back = _backField.text;
  }

  @override
  void initState() {
    super.initState();
    startStack();
  }

  Future<void> getCurrentStack() async {
  await db.collection("flashcards").where("date", isLessThan: DateTime.now()).get().then((snapshot) {
    for(var document in snapshot.docs) {
      var data = document.data();
      currentStack.add([data['front'], data['back'], data['span'], document.id]);
    }
    currentStack.shuffle();
  });  
  }

  void startStack() async{
    await getCurrentStack();
    setState(() {
      _cardsInStack = currentStack.length;
      showNextCard();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(child: Text("Cards left: $_cardsInStack", style: TextStyle(fontSize: 40),),),
              thereAreCards ? Flashcard(front: front, back: back) : SizedBox(width: 300, height: 300, 
              child: Card(
                color: Colors.grey,
                child: Center(
                  child: Text(style: TextStyle(color: Colors.black), "No cards left!")),
            ),
          ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(onTap: correct, child: Icon(Icons.check, color: Colors.green, size: 80.0)),
                  SizedBox(width: 100, height: 100,),
                  GestureDetector(onTap: showNextCard, child: Icon(Icons.clear, color: Colors.red, size: 80)),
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
              ElevatedButton(onPressed: () async {
                getText();
                if (front.isNotEmpty && back.isNotEmpty) {addCard(front, back); 
                setState(() {
                  if (!thereAreCards) {showNextCard(); 
                  //print("there are no cards");
                  }
                  _cardsInStack = currentStack.length + 1;
                });
                clearFields();}
              } , child: Icon(Icons.add)),
            ],
          ),
        ),
      ),
    );
  } 
}
