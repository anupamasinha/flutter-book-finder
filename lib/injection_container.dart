import 'package:http/http.dart' as http;

import 'core/network/network_info.dart';
import 'data/datasources/book_local_data_source.dart';
import 'data/datasources/book_remote_data_source.dart';
import 'data/repositories/book_repository_impl.dart';
import 'domain/repositories/book_repository.dart';
import 'domain/usecases/get_saved_books.dart';
import 'domain/usecases/save_book.dart';
import 'domain/usecases/search_books.dart';
import 'presentation/bloc/book_details/book_details_bloc.dart';
import 'presentation/bloc/book_search/book_search_bloc.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  // External dependencies
  late http.Client httpClient;
  
  // Data sources
  late BookRemoteDataSource bookRemoteDataSource;
  late BookLocalDataSource bookLocalDataSource;
  
  // Repository
  late BookRepository bookRepository;
  
  // Use cases
  late SearchBooks searchBooks;
  late SaveBook saveBook;
  late GetSavedBooks getSavedBooks;
  
  // BLoCs
  late BookSearchBloc bookSearchBloc;
  late BookDetailsBloc bookDetailsBloc;

  Future<void> init() async {
    // External dependencies
    httpClient = http.Client();
    
    // Data sources
    bookRemoteDataSource = BookRemoteDataSourceImpl(client: httpClient);
    bookLocalDataSource = BookLocalDataSourceImpl();
    
    // Repository
    bookRepository = BookRepositoryImpl(
      remoteDataSource: bookRemoteDataSource,
      localDataSource: bookLocalDataSource,
    );
    
    // Use cases
    searchBooks = SearchBooks(bookRepository);
    saveBook = SaveBook(bookRepository);
    getSavedBooks = GetSavedBooks(bookRepository);
    
    // BLoCs
    bookSearchBloc = BookSearchBloc(searchBooks: searchBooks);
    bookDetailsBloc = BookDetailsBloc(
      saveBook: saveBook,
      getSavedBooks: getSavedBooks,
    );
  }

  void reset() {
    httpClient.close();
  }
}
