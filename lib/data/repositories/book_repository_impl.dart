import 'package:dartz/dartz.dart';

import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';
import '../datasources/book_local_data_source.dart';
import '../datasources/book_remote_data_source.dart';
import '../models/book_model.dart';

class BookRepositoryImpl implements BookRepository {
  final BookRemoteDataSource remoteDataSource;
  final BookLocalDataSource localDataSource;

  BookRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Book>>> searchBooks(
      String query, int page) async {
    try {
      final remoteBooks = await remoteDataSource.searchBooks(query, page);
      return Right(remoteBooks);
    } on ServerException {
      return const Left(ServerFailure());
    } on ConnectionException {
      return const Left(ConnectionFailure());
    } catch (e) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Book>> getBookDetails(String key) async {
    try {
      // Try to get from local storage first
      final localBook = await localDataSource.getBook(key);
      if (localBook != null) {
        return Right(localBook);
      }

      // If not found locally, we don't fetch from remote since 
      // the book data should be passed directly to the details page
      return const Left(ServerFailure());
    } on CacheException {
      return const Left(CacheFailure());
    } catch (e) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveBook(Book book) async {
    try {
      final bookModel = BookModel(
        key: book.key,
        title: book.title,
        authors: book.authors,
        coverUrl: book.coverUrl,
        firstPublishYear: book.firstPublishYear,
        subjects: book.subjects,
      );
      await localDataSource.saveBook(bookModel);
      return const Right(null);
    } on CacheException {
      return const Left(CacheFailure());
    } catch (e) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Book>>> getSavedBooks() async {
    try {
      final localBooks = await localDataSource.getSavedBooks();
      return Right(localBooks);
    } on CacheException {
      return const Left(CacheFailure());
    } catch (e) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteBook(String key) async {
    try {
      await localDataSource.deleteBook(key);
      return const Right(null);
    } on CacheException {
      return const Left(CacheFailure());
    } catch (e) {
      return const Left(CacheFailure());
    }
  }
}
