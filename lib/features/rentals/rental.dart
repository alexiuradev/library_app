class Rental {
  final int rentalId;
  final int bookId;
  final String bookTitle;
  final DateTime rentedAt;
  final DateTime dueAt;

  Rental({
    required this.rentalId,
    required this.bookId,
    required this.bookTitle,
    required this.rentedAt,
    required this.dueAt,
  });

  factory Rental.fromJson(Map<String, dynamic> json) {
    return Rental(
      rentalId: (json['rentalId'] as num).toInt(),
      bookId: (json['bookId'] as num).toInt(),
      bookTitle: json['bookTitle'] as String,
      rentedAt: DateTime.parse(json['rentedAt'] as String),
      dueAt: DateTime.parse(json['dueAt'] as String),
    );
  }
}
