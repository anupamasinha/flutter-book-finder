import 'package:equatable/equatable.dart';

class Book extends Equatable {
  final String key;
  final String title;
  final List<String> authors;
  final String? coverUrl;
  final int? firstPublishYear;
  final List<String>? subjects;

  const Book({
    required this.key,
    required this.title,
    required this.authors,
    this.coverUrl,
    this.firstPublishYear,
    this.subjects,
  });

  @override
  List<Object?> get props => [
        key,
        title,
        authors,
        coverUrl,
        firstPublishYear,
        subjects,
      ];
}
