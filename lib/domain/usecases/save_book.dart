import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/book.dart';
import '../repositories/book_repository.dart';

class SaveBook implements UseCase<void, SaveBookParams> {
  final BookRepository repository;

  SaveBook(this.repository);

  @override
  Future<Either<Failure, void>> call(SaveBookParams params) async {
    return await repository.saveBook(params.book);
  }
}

class SaveBookParams extends Equatable {
  final Book book;

  const SaveBookParams({required this.book});

  @override
  List<Object> get props => [book];
}
