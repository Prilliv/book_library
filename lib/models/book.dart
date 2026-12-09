class Book {
  final int? id;
  final String title;
  final String author;
  final int pages;
  final String genre;
  final bool isRead;
  final DateTime addedDate;

  Book({
    this.id,
    required this.title,
    required this.author,
    required this.pages,
    required this.genre,
    this.isRead = false,
    DateTime? addedDate,
  }) : addedDate = addedDate ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'pages': pages,
      'genre': genre,
      'isRead': isRead ? 1 : 0,
      'addedDate': addedDate.toIso8601String(),
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as int?,
      title: map['title'] as String,
      author: map['author'] as String,
      pages: map['pages'] as int,
      genre: map['genre'] as String,
      isRead: (map['isRead'] as int) == 1,
      addedDate: DateTime.parse(map['addedDate'] as String),
    );
  }

  Book copyWith({
    int? id,
    String? title,
    String? author,
    int? pages,
    String? genre,
    bool? isRead,
    DateTime? addedDate,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      pages: pages ?? this.pages,
      genre: genre ?? this.genre,
      isRead: isRead ?? this.isRead,
      addedDate: addedDate ?? this.addedDate,
    );
  }

  @override
  String toString() {
    return 'Book{id: $id, title: $title, author: $author, pages: $pages, genre: $genre, isRead: $isRead, addedDate: $addedDate}';
  }
}
