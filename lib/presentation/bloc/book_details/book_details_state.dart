import 'package:equatable/equatable.dart';

import '../../../domain/entities/book.dart';

abstract class BookDetailsState extends Equatable {
  const BookDetailsState();

  @override
  List<Object?> get props => [];
}

class BookDetailsInitial extends BookDetailsState {}

class BookDetailsLoading extends BookDetailsState {}

class BookDetailsLoaded extends BookDetailsState {
  final Book book;
  final bool isSaved;

  const BookDetailsLoaded({
    required this.book,
    required this.isSaved,
  });

  BookDetailsLoaded copyWith({
    Book? book,
    bool? isSaved,
  }) {
    return BookDetailsLoaded(
      book: book ?? this.book,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  @override
  List<Object> get props => [book, isSaved];
}

class BookDetailsSaving extends BookDetailsLoaded {
  const BookDetailsSaving({
    required Book book,
    required bool isSaved,
  }) : super(book: book, isSaved: isSaved);
}

class BookDetailsError extends BookDetailsState {
  final String message;

  const BookDetailsError(this.message);

  @override
  List<Object> get props => [message];
}
