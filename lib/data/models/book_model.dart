import '../../domain/entities/book.dart';

class BookModel extends Book {
  const BookModel({
    required super.key,
    required super.title,
    required super.authors,
    super.coverUrl,
    super.firstPublishYear,
    super.subjects,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    // Extract cover URL from cover_i if available
    String? coverUrl;
    if (json['cover_i'] != null) {
      coverUrl = 'https://covers.openlibrary.org/b/id/${json['cover_i']}-M.jpg';
    }

    // Extract authors from author_name
    List<String> authors = [];
    if (json['author_name'] != null) {
      authors = List<String>.from(json['author_name']);
    }

    // Extract subjects
    List<String>? subjects;
    if (json['subject'] != null) {
      subjects = List<String>.from(json['subject']);
    }

    return BookModel(
      key: json['key'] ?? '',
      title: json['title'] ?? '',
      authors: authors,
      coverUrl: coverUrl,
      firstPublishYear: json['first_publish_year'],
      subjects: subjects,
    );
  }

  factory BookModel.fromDatabase(Map<String, dynamic> json) {
    return BookModel(
      key: json['key'] ?? '',
      title: json['title'] ?? '',
      authors: json['authors']?.split(',') ?? [],
      coverUrl: json['coverUrl'],
      firstPublishYear: json['firstPublishYear'],
      subjects: json['subjects']?.split(','),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'title': title,
      'author_name': authors,
      'cover_i': coverUrl?.split('/').last.split('-').first,
      'first_publish_year': firstPublishYear,
      'subject': subjects,
    };
  }

  Map<String, dynamic> toDatabase() {
    return {
      'key': key,
      'title': title,
      'authors': authors.join(','),
      'coverUrl': coverUrl,
      'firstPublishYear': firstPublishYear,
      'subjects': subjects?.join(','),
    };
  }
}
