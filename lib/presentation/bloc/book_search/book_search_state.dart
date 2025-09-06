import 'package:equatable/equatable.dart';

import '../../../domain/entities/book.dart';

abstract class BookSearchState extends Equatable {
  const BookSearchState();

  @override
  List<Object> get props => [];
}

class BookSearchInitial extends BookSearchState {}

class BookSearchLoading extends BookSearchState {}

class BookSearchLoaded extends BookSearchState {
  final List<Book> books;
  final bool hasReachedMax;
  final int currentPage;
  final String currentQuery;

  const BookSearchLoaded({
    this.books = const <Book>[],
    this.hasReachedMax = false,
    this.currentPage = 1,
    this.currentQuery = '',
  });

  BookSearchLoaded copyWith({
    List<Book>? books,
    bool? hasReachedMax,
    int? currentPage,
    String? currentQuery,
  }) {
    return BookSearchLoaded(
      books: books ?? this.books,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      currentQuery: currentQuery ?? this.currentQuery,
    );
  }

  @override
  List<Object> get props => [books, hasReachedMax, currentPage, currentQuery];
}

class BookSearchLoadingMore extends BookSearchLoaded {
  const BookSearchLoadingMore({
    required List<Book> books,
    required bool hasReachedMax,
    required int currentPage,
    required String currentQuery,
  }) : super(
          books: books,
          hasReachedMax: hasReachedMax,
          currentPage: currentPage,
          currentQuery: currentQuery,
        );
}

class BookSearchError extends BookSearchState {
  final String message;

  const BookSearchError(this.message);

  @override
  List<Object> get props => [message];
}
