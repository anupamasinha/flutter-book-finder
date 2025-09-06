import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/book.dart';

abstract class BookRepository {
  Future<Either<Failure, List<Book>>> searchBooks(String query, int page);
  Future<Either<Failure, Book>> getBookDetails(String key);
  Future<Either<Failure, void>> saveBook(Book book);
  Future<Either<Failure, List<Book>>> getSavedBooks();
  Future<Either<Failure, void>> deleteBook(String key);
}
