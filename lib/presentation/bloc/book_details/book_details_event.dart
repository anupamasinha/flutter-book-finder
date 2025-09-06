import 'package:equatable/equatable.dart';

import '../../../domain/entities/book.dart';

abstract class BookDetailsEvent extends Equatable {
  const BookDetailsEvent();

  @override
  List<Object> get props => [];
}

class LoadBookDetailsEvent extends BookDetailsEvent {
  final Book book;

  const LoadBookDetailsEvent(this.book);

  @override
  List<Object> get props => [book];
}

class SaveBookEvent extends BookDetailsEvent {
  final Book book;

  const SaveBookEvent(this.book);

  @override
  List<Object> get props => [book];
}

class DeleteBookEvent extends BookDetailsEvent {
  final String key;

  const DeleteBookEvent(this.key);

  @override
  List<Object> get props => [key];
}
