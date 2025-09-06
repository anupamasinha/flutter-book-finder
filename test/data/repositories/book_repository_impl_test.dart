import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:flutter_demo1/core/error/exceptions.dart' as core_exceptions;
import 'package:flutter_demo1/core/error/failures.dart';
import 'package:flutter_demo1/data/models/book_model.dart';
import 'package:flutter_demo1/data/datasources/book_local_data_source.dart';
import 'package:flutter_demo1/data/datasources/book_remote_data_source.dart';
import 'package:flutter_demo1/data/repositories/book_repository_impl.dart';
import 'package:flutter_demo1/domain/entities/book.dart';

class MockBookRemoteDataSource extends Mock implements BookRemoteDataSource {}
class MockBookLocalDataSource extends Mock implements BookLocalDataSource {}

class FakeBookModel extends Fake implements BookModel {}

void main() {
  late BookRepositoryImpl repository;
  late MockBookRemoteDataSource mockRemoteDataSource;
  late MockBookLocalDataSource mockLocalDataSource;

  setUpAll(() {
    registerFallbackValue(FakeBookModel());
  });

  setUp(() {
    mockRemoteDataSource = MockBookRemoteDataSource();
    mockLocalDataSource = MockBookLocalDataSource();
    repository = BookRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  group('searchBooks', () {
    const tQuery = 'test query';
    const tPage = 1;
    const tBookModelList = [
      BookModel(
        key: '/works/OL123456W',
        title: 'Test Book',
        authors: ['Test Author'],
        coverUrl: 'https://covers.openlibrary.org/b/id/123-M.jpg',
        firstPublishYear: 2023,
        subjects: ['Fiction', 'Test'],
      ),
    ];

    test(
      'should return remote data when the call to remote data source is successful',
      () async {
        // arrange
        when(() => mockRemoteDataSource.searchBooks(any(), any()))
            .thenAnswer((_) async => tBookModelList);

        // act
        final result = await repository.searchBooks(tQuery, tPage);

        // assert
        verify(() => mockRemoteDataSource.searchBooks(tQuery, tPage));
        expect(result, equals(const Right(tBookModelList)));
      },
    );

    test(
      'should return server failure when the call to remote data source is unsuccessful',
      () async {
        // arrange
        when(() => mockRemoteDataSource.searchBooks(any(), any()))
            .thenThrow(core_exceptions.ServerException());

        // act
        final result = await repository.searchBooks(tQuery, tPage);

        // assert
        verify(() => mockRemoteDataSource.searchBooks(tQuery, tPage));
        expect(result, equals(const Left(ServerFailure())));
      },
    );

    test(
      'should return connection failure when the device has no internet',
      () async {
        // arrange
        when(() => mockRemoteDataSource.searchBooks(any(), any()))
            .thenThrow(core_exceptions.ConnectionException());

        // act
        final result = await repository.searchBooks(tQuery, tPage);

        // assert
        verify(() => mockRemoteDataSource.searchBooks(tQuery, tPage));
        expect(result, equals(const Left(ConnectionFailure())));
      },
    );
  });

  group('saveBook', () {
    const tBook = Book(
      key: '/works/OL123456W',
      title: 'Test Book',
      authors: ['Test Author'],
      coverUrl: 'https://covers.openlibrary.org/b/id/123-M.jpg',
      firstPublishYear: 2023,
      subjects: ['Fiction', 'Test'],
    );

    test(
      'should return success when saving book is successful',
      () async {
        // arrange
        when(() => mockLocalDataSource.saveBook(any()))
            .thenAnswer((_) async {});

        // act
        final result = await repository.saveBook(tBook);

        // assert
        verify(() => mockLocalDataSource.saveBook(any()));
        expect(result, equals(const Right(null)));
      },
    );

    test(
      'should return database failure when saving book fails',
      () async {
        // arrange
        when(() => mockLocalDataSource.saveBook(any()))
            .thenThrow(core_exceptions.CacheException());

        // act
        final result = await repository.saveBook(tBook);

        // assert
        verify(() => mockLocalDataSource.saveBook(any()));
        expect(result, equals(const Left(CacheFailure())));
      },
    );
  });
}
