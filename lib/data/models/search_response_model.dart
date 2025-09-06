import 'book_model.dart';

class SearchResponseModel {
  final int numFound;
  final int start;
  final bool numFoundExact;
  final List<BookModel> docs;

  const SearchResponseModel({
    required this.numFound,
    required this.start,
    required this.numFoundExact,
    required this.docs,
  });

  factory SearchResponseModel.fromJson(Map<String, dynamic> json) {
    return SearchResponseModel(
      numFound: json['numFound'] ?? 0,
      start: json['start'] ?? 0,
      numFoundExact: json['numFoundExact'] ?? false,
      docs: (json['docs'] as List<dynamic>?)
              ?.map((doc) => BookModel.fromJson(doc))
              .toList() ??
          [],
    );
  }
}
