class FactCard {
  const FactCard({
    required this.front,
    required this.back,
    required this.span,
    required this.date,
    required this.id,
  });

  final String front;
  final String back;
  final int span;
  final DateTime date;
  final String id;

  
  factory FactCard.fromMap(Map<String, dynamic> map, String id) {
    return FactCard(
      front: map['front'] as String,
      back: map['back'] as String,
      span: map['span'] as int,
      date: map['date'] as DateTime, 
      id: id,
    );
  }

  // Konvertera till Firebase
  Map<String, dynamic> toMap() {
    return {                                                                              
      'front': front,
      'back': back,
      'span': span,
      'date': date,
    };
  }                                                                                                                                                                                                                                 

  // copyWith för immutability
  FactCard copyWith({
    String? front,
    String? back,
    int? span,
    DateTime? date,
    String? id,
  }) {
    return FactCard(
      front: front ?? this.front,
      back: back ?? this.back,
      span: span ?? this.span,
      date: date ?? this.date,
      id: id ?? this.id,
    );
  }
}