class LibraryTitle {
  final int id;
  final String title;
  final String author;
  final String description;
  final int availableCopies;
  final String category;

  const LibraryTitle({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.availableCopies,
    this.category = 'Books',
  });

  factory LibraryTitle.fromJson(Map<String, dynamic> json) {
    return LibraryTitle(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      availableCopies:
          int.tryParse(json['available_copies']?.toString() ?? '') ?? 0,
      category: json['category']?.toString().trim().isNotEmpty == true
          ? json['category'].toString()
          : 'Books',
    );
  }
}
