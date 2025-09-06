import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/error/exceptions.dart';
import '../models/book_model.dart';
import '../models/search_response_model.dart';

abstract class BookRemoteDataSource {
  Future<List<BookModel>> searchBooks(String query, int page);
  Future<BookModel> getBookDetails(String key);
}

class BookRemoteDataSourceImpl implements BookRemoteDataSource {
  final http.Client client;

  BookRemoteDataSourceImpl({required this.client});

  @override
  Future<List<BookModel>> searchBooks(String query, int page) async {
    final url = Uri.parse(
      'https://openlibrary.org/search.json?title=${Uri.encodeComponent(query)}&page=$page&limit=20',
    );

    try {
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final searchResponse = SearchResponseModel.fromJson(
          json.decode(response.body),
        );
        return searchResponse.docs;
      } else {
        throw ServerException();
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ConnectionException();
    }
  }

  @override
  Future<BookModel> getBookDetails(String key) async {
    // For this implementation, we'll throw an exception since we don't need
    // to fetch individual book details from the API - we already have the data
    // from search results. The repository will handle this by using cached data.
    throw ServerException();
  }

}
