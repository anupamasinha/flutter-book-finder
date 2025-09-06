import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:flutter_demo1/domain/entities/book.dart';
import 'package:flutter_demo1/domain/repositories/book_repository.dart';
import 'package:flutter_demo1/domain/usecases/search_books.dart';
import 'package:flutter_demo1/core/error/failures.dart';

class MockBookRepository extends Mock implements BookRepository {}

void main() {
  late SearchBooks usecase;
  late MockBookRepository mockBookRepository;

  setUp(() {
    mockBookRepository = MockBookRepository();
    usecase = SearchBooks(mockBookRepository);
  });

  const tQuery = 'test query';
  const tPage = 1;
  const tBookList = [
    Book(
      key: '/works/OL123456W',
      title: 'Test Book',
      authors: ['Test Author'],
      coverUrl: 'https://covers.openlibrary.org/b/id/123-M.jpg',
      firstPublishYear: 2023,
      subjects: ['Fiction', 'Test'],
    ),
  ];

  test(
    'should get books from the repository',
    () async {
      // arrange
      when(() => mockBookRepository.searchBooks(any(), any()))
          .thenAnswer((_) async => const Right(tBookList));

      // act
      final result = await usecase(const SearchBooksParams(
        query: tQuery,
        page: tPage,
      ));

      // assert
      expect(result, equals(const Right(tBookList)));
      verify(() => mockBookRepository.searchBooks(tQuery, tPage));
      verifyNoMoreInteractions(mockBookRepository);
    },
  );

  test(
    'should return ServerFailure when repository fails',
    () async {
      // arrange
      when(() => mockBookRepository.searchBooks(any(), any()))
          .thenAnswer((_) async => const Left(ServerFailure()));

      // act
      final result = await usecase(const SearchBooksParams(
        query: tQuery,
        page: tPage,
      ));

      // assert
      expect(result, equals(const Left(ServerFailure())));
      verify(() => mockBookRepository.searchBooks(tQuery, tPage));
      verifyNoMoreInteractions(mockBookRepository);
    },
  );
}
