import 'package:flutter/material.dart';

class Flashcard extends StatefulWidget {
  const Flashcard({super.key, required this.front, required this.back});

  final String front;
  final String back;


  @override
  State<Flashcard> createState() => _FlashcardState();
}

class _FlashcardState extends State<Flashcard> {
  
  bool isShowingAnswer = true;
  String _cardText = "";

  @override
  void initState() {
    super.initState();
    _cardText = widget.front;
  }

  @override
  void didUpdateWidget(covariant Flashcard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.front != oldWidget.front) {
      setState(() {
        _cardText = widget.front;
        isShowingAnswer = true;
        //print("flashcard is loaded");
      });
    }
  }
  
  
  void flipCard() {
    setState(() {
      isShowingAnswer ? _cardText = widget.back : _cardText = widget.front;
      isShowingAnswer = !isShowingAnswer;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: flipCard,
      child: Center(
        child: SizedBox(
          width: 300,
          height: 300,
          child: Card(
            elevation: 10,
            color: Colors.blue,
            child: Center(
              child: Text(style: TextStyle(color: Colors.white), _cardText)),
          ),
        ),
      ),
    );
  }
}