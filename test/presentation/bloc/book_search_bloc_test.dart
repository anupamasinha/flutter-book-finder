import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:flutter_demo1/core/error/failures.dart';
import 'package:flutter_demo1/domain/entities/book.dart';
import 'package:flutter_demo1/domain/usecases/search_books.dart';
import 'package:flutter_demo1/presentation/bloc/book_search/book_search_bloc.dart';
import 'package:flutter_demo1/presentation/bloc/book_search/book_search_event.dart';
import 'package:flutter_demo1/presentation/bloc/book_search/book_search_state.dart';

class MockSearchBooks extends Mock implements SearchBooks {}

void main() {
  late BookSearchBloc bloc;
  late MockSearchBooks mockSearchBooks;

  setUp(() {
    mockSearchBooks = MockSearchBooks();
    bloc = BookSearchBloc(searchBooks: mockSearchBooks);
  });

  tearDown(() {
    bloc.close();
  });

  test('initial state should be BookSearchInitial', () {
    expect(bloc.state, equals(BookSearchInitial()));
  });

  group('SearchBooksEvent', () {
    const tQuery = 'test query';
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

    setUpAll(() {
      registerFallbackValue(const SearchBooksParams(query: '', page: 1));
    });

    blocTest<BookSearchBloc, BookSearchState>(
      'should emit [BookSearchLoading, BookSearchLoaded] when data is gotten successfully',
      build: () {
        when(() => mockSearchBooks(any()))
            .thenAnswer((_) async => const Right(tBookList));
        return bloc;
      },
      act: (bloc) => bloc.add(const SearchBooksEvent(tQuery)),
      expect: () => [
        BookSearchLoading(),
        const BookSearchLoaded(
          books: tBookList,
          hasReachedMax: true, // Because tBookList.length < 20
          currentPage: 1,
          currentQuery: tQuery,
        ),
      ],
    );

    blocTest<BookSearchBloc, BookSearchState>(
      'should emit [BookSearchLoading, BookSearchError] when getting data fails',
      build: () {
        when(() => mockSearchBooks(any()))
            .thenAnswer((_) async => const Left(ServerFailure()));
        return bloc;
      },
      act: (bloc) => bloc.add(const SearchBooksEvent(tQuery)),
      expect: () => [
        BookSearchLoading(),
        const BookSearchError('Server Error'),
      ],
    );

    blocTest<BookSearchBloc, BookSearchState>(
      'should emit [BookSearchInitial] when query is empty',
      build: () => bloc,
      act: (bloc) => bloc.add(const SearchBooksEvent('')),
      expect: () => [
        BookSearchInitial(),
      ],
    );
  });

  group('LoadMoreBooksEvent', () {
    const tQuery = 'test query';
    const tExistingBooks = [
      Book(
        key: '/works/OL123456W',
        title: 'Test Book 1',
        authors: ['Test Author 1'],
      ),
    ];
    const tNewBooks = [
      Book(
        key: '/works/OL789012W',
        title: 'Test Book 2',
        authors: ['Test Author 2'],
      ),
    ];

    setUpAll(() {
      registerFallbackValue(const SearchBooksParams(query: '', page: 1));
    });

    blocTest<BookSearchBloc, BookSearchState>(
      'should emit [BookSearchLoadingMore, BookSearchLoaded] with combined books when successful',
      build: () {
        when(() => mockSearchBooks(any()))
            .thenAnswer((_) async => const Right(tNewBooks));
        return bloc;
      },
      seed: () => const BookSearchLoaded(
        books: tExistingBooks,
        hasReachedMax: false,
        currentPage: 1,
        currentQuery: tQuery,
      ),
      act: (bloc) => bloc.add(const LoadMoreBooksEvent()),
      expect: () => [
        const BookSearchLoadingMore(
          books: tExistingBooks,
          hasReachedMax: false,
          currentPage: 1,
          currentQuery: tQuery,
        ),
        const BookSearchLoaded(
          books: [...tExistingBooks, ...tNewBooks],
          hasReachedMax: true, // Because tNewBooks.length < 20
          currentPage: 2,
          currentQuery: tQuery,
        ),
      ],
    );

    blocTest<BookSearchBloc, BookSearchState>(
      'should not emit anything when hasReachedMax is true',
      build: () => bloc,
      seed: () => const BookSearchLoaded(
        books: tExistingBooks,
        hasReachedMax: true,
        currentPage: 1,
        currentQuery: tQuery,
      ),
      act: (bloc) => bloc.add(const LoadMoreBooksEvent()),
      expect: () => [],
    );
  });
}
