class Book {
  final int id;
  final String title;
  final String isbn;
  final int? publicationYear;
  final String authorName;
  final int availableCopies;

  Book({
    required this.id,
    required this.title,
    required this.isbn,
    required this.publicationYear,
    required this.authorName,
    required this.availableCopies,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      isbn: json['isbn'],
      publicationYear: json['publicationYear'],
      authorName: json['authorName'] ?? '',
      availableCopies: json['availableCopies'] ?? 0,
    );
  }

  Book copyWith({int? availableCopies}) {
    return Book(
      id: id,
      title: title,
      authorName: authorName,
      isbn: isbn,
      publicationYear: publicationYear,
      availableCopies: availableCopies ?? this.availableCopies,
    );
  }
}
