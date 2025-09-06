import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/book.dart';
import '../repositories/book_repository.dart';

class SearchBooks implements UseCase<List<Book>, SearchBooksParams> {
  final BookRepository repository;

  SearchBooks(this.repository);

  @override
  Future<Either<Failure, List<Book>>> call(SearchBooksParams params) async {
    return await repository.searchBooks(params.query, params.page);
  }
}

class SearchBooksParams extends Equatable {
  final String query;
  final int page;

  const SearchBooksParams({required this.query, required this.page});

  @override
  List<Object> get props => [query, page];
}
