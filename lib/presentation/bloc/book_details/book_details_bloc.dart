import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../domain/usecases/save_book.dart';
import '../../../domain/usecases/get_saved_books.dart';
import '../../../core/usecases/usecase.dart';
import 'book_details_event.dart';
import 'book_details_state.dart';

class BookDetailsBloc extends Bloc<BookDetailsEvent, BookDetailsState> {
  final SaveBook saveBook;
  final GetSavedBooks getSavedBooks;

  BookDetailsBloc({
    required this.saveBook,
    required this.getSavedBooks,
  }) : super(BookDetailsInitial()) {
    on<LoadBookDetailsEvent>(_onLoadBookDetails);
    on<SaveBookEvent>(_onSaveBook);
    on<DeleteBookEvent>(_onDeleteBook);
  }

  Future<void> _onLoadBookDetails(
    LoadBookDetailsEvent event,
    Emitter<BookDetailsState> emit,
  ) async {
    emit(BookDetailsLoading());

    // We already have the book data from the search results
    final book = event.book;
    
    try {
      // Just check if book is saved locally
      final savedBooksResult = await getSavedBooks(NoParams());
      savedBooksResult.fold(
        (failure) {
          print("🐛 DEBUG: getSavedBooks failed with: $failure");
          // Don't show error to user, just assume not saved
          emit(BookDetailsLoaded(book: book, isSaved: false));
        },
        (savedBooks) {
          final isSaved = savedBooks.any((savedBook) => savedBook.key == book.key);
          print("🔍 DEBUG: Book saved status: $isSaved");
          emit(BookDetailsLoaded(book: book, isSaved: isSaved));
        },
      );
    } catch (e) {
      print("🐛 DEBUG: Exception in _onLoadBookDetails: $e");
      // Don't show error to user, just show the book with unknown saved status
      emit(BookDetailsLoaded(book: book, isSaved: false));
    }
  }

  Future<void> _onSaveBook(
    SaveBookEvent event,
    Emitter<BookDetailsState> emit,
  ) async {

    final currentState = state;
    if (currentState is BookDetailsLoaded) {
      emit(BookDetailsSaving(
        book: currentState.book,
        isSaved: currentState.isSaved,
      ));

      try {
        final result = await saveBook(SaveBookParams(book: event.book));

        result.fold(
          (failure) {
            print("🐛 DEBUG: Save book failed with: $failure");
            emit(BookDetailsLoaded(
              book: currentState.book,
              isSaved: currentState.isSaved,
            ));
          },
          (_) {
            print("✅ DEBUG: Book saved successfully");
            emit(BookDetailsLoaded(
              book: currentState.book,
              isSaved: true,
            ));
          },
        );
      } catch (e) {
        print("🐛 DEBUG: Exception in _onSaveBook: $e");
        emit(BookDetailsLoaded(
          book: currentState.book,
          isSaved: currentState.isSaved,
        ));
      }
    }
  }

  Future<void> _onDeleteBook(
    DeleteBookEvent event,
    Emitter<BookDetailsState> emit,
  ) async {
    final currentState = state;
    if (currentState is BookDetailsLoaded) {
      emit(BookDetailsSaving(
        book: currentState.book,
        isSaved: currentState.isSaved,
      ));

      try {
        // For now, we'll simulate the deletion since DeleteBook usecase isn't implemented
        print("🗑️ DEBUG: Simulating book deletion");
        emit(BookDetailsLoaded(
          book: currentState.book,
          isSaved: false,
        ));
      } catch (e) {
        print("🐛 DEBUG: Exception in _onDeleteBook: $e");
        emit(BookDetailsLoaded(
          book: currentState.book,
          isSaved: currentState.isSaved,
        ));
      }
    }
  }

  BookDetailsError _mapFailureToMessage(failure) {
    switch (failure.runtimeType) {
      case const (ServerFailure):
        return const BookDetailsError('Server Error');
      case const (ConnectionFailure):
        return const BookDetailsError('Connection Error');
      case const (CacheFailure):
        return const BookDetailsError('Cache Error');
      default:
        return const BookDetailsError('Unexpected Error');
    }
  }
}
