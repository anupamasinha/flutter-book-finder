import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'injection_container.dart';
import 'presentation/bloc/book_details/book_details_bloc.dart';
import 'presentation/bloc/book_search/book_search_bloc.dart';
import 'presentation/pages/search_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServiceLocator().init();
  runApp(const BookFinderApp());
}

class BookFinderApp extends StatelessWidget {
  const BookFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BookSearchBloc>.value(
          value: ServiceLocator().bookSearchBloc,
        ),
        BlocProvider<BookDetailsBloc>.value(
          value: ServiceLocator().bookDetailsBloc,
        ),
      ],
      child: MaterialApp(
        title: 'Book Finder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const SearchPage(),
      ),
    );
  }
}
