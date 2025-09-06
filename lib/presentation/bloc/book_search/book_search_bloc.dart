import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../domain/usecases/search_books.dart';
import 'book_search_event.dart';
import 'book_search_state.dart';

class BookSearchBloc extends Bloc<BookSearchEvent, BookSearchState> {
  final SearchBooks searchBooks;

  BookSearchBloc({required this.searchBooks}) : super(BookSearchInitial()) {
    on<SearchBooksEvent>(_onSearchBooks);
    on<LoadMoreBooksEvent>(_onLoadMoreBooks);
    on<RefreshBooksEvent>(_onRefreshBooks);
  }

  Future<void> _onSearchBooks(
    SearchBooksEvent event,
    Emitter<BookSearchState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      emit(BookSearchInitial());
      return;
    }

    emit(BookSearchLoading());

    final result = await searchBooks(
      SearchBooksParams(query: event.query, page: 1),
    );

    result.fold(
      (failure) => emit(_mapFailureToMessage(failure)),
      (books) => emit(BookSearchLoaded(
        books: books,
        hasReachedMax: books.length < 20,
        currentPage: 1,
        currentQuery: event.query,
      )),
    );
  }

  Future<void> _onLoadMoreBooks(
    LoadMoreBooksEvent event,
    Emitter<BookSearchState> emit,
  ) async {
    final currentState = state;
    if (currentState is! BookSearchLoaded || currentState.hasReachedMax) {
      return;
    }

    emit(BookSearchLoadingMore(
      books: currentState.books,
      hasReachedMax: currentState.hasReachedMax,
      currentPage: currentState.currentPage,
      currentQuery: currentState.currentQuery,
    ));

    final nextPage = currentState.currentPage + 1;
    final result = await searchBooks(
      SearchBooksParams(query: currentState.currentQuery, page: nextPage),
    );

    result.fold(
      (failure) => emit(BookSearchLoaded(
        books: currentState.books,
        hasReachedMax: currentState.hasReachedMax,
        currentPage: currentState.currentPage,
        currentQuery: currentState.currentQuery,
      )),
      (newBooks) {
        final updatedBooks = List.of(currentState.books)..addAll(newBooks);
        emit(BookSearchLoaded(
          books: updatedBooks,
          hasReachedMax: newBooks.length < 20,
          currentPage: nextPage,
          currentQuery: currentState.currentQuery,
        ));
      },
    );
  }

  Future<void> _onRefreshBooks(
    RefreshBooksEvent event,
    Emitter<BookSearchState> emit,
  ) async {
    final currentState = state;
    if (currentState is BookSearchLoaded) {
      add(SearchBooksEvent(currentState.currentQuery));
    }
  }

  BookSearchError _mapFailureToMessage(failure) {
    switch (failure.runtimeType) {
      case const (ServerFailure):
        return const BookSearchError('Server Error');
      case const (ConnectionFailure):
        return const BookSearchError('Connection Error');
      default:
        return const BookSearchError('Unexpected Error');
    }
  }
}
