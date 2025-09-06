import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../domain/entities/book.dart';
import '../bloc/book_details/book_details_bloc.dart';
import '../bloc/book_details/book_details_event.dart';
import '../bloc/book_details/book_details_state.dart';

class BookDetailsPage extends StatefulWidget {
  final Book book;

  const BookDetailsPage({
    super.key,
    required this.book,
  });

  @override
  State<BookDetailsPage> createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controller
    _rotationController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );
    
    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.linear,
    ));

    // Start the rotation animation
    _rotationController.repeat();

    // Load book details
    context.read<BookDetailsBloc>().add(LoadBookDetailsEvent(widget.book));
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          BlocBuilder<BookDetailsBloc, BookDetailsState>(
            builder: (context, state) {
              if (state is BookDetailsLoaded) {
                return IconButton(
                  icon: Icon(
                    state.isSaved ? Icons.favorite : Icons.favorite_border,
                    color: state.isSaved ? Colors.red : null,
                  ),
                  onPressed: () {
                    if (state.isSaved) {
                      context.read<BookDetailsBloc>().add(
                        DeleteBookEvent(widget.book.key),
                      );
                    } else {
                      context.read<BookDetailsBloc>().add(
                        SaveBookEvent(widget.book),
                      );
                    }
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<BookDetailsBloc, BookDetailsState>(
        builder: (context, state) {
          if (state is BookDetailsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is BookDetailsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<BookDetailsBloc>().add(
                        LoadBookDetailsEvent(widget.book),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is BookDetailsLoaded || state is BookDetailsSaving) {
            final book = state is BookDetailsLoaded ? state.book : widget.book;
            final isSaving = state is BookDetailsSaving;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Animated book cover
                  Center(
                    child: Hero(
                      tag: 'book_${book.key}',
                      child: AnimatedBuilder(
                        animation: _rotationAnimation,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _rotationAnimation.value * 2 * 3.14159,
                            child: Container(
                              width: 200,
                              height: 280,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: book.coverUrl != null
                                    ? CachedNetworkImage(
                                        imageUrl: book.coverUrl!,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            Container(
                                          color: Colors.grey[300],
                                          child: const Icon(
                                            Icons.book,
                                            size: 100,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            Container(
                                          color: Colors.grey[300],
                                          child: const Icon(
                                            Icons.book,
                                            size: 100,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        color: Colors.grey[300],
                                        child: const Icon(
                                          Icons.book,
                                          size: 100,
                                          color: Colors.grey,
                                        ),
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Book title
                  Text(
                    book.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Authors
                  if (book.authors.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.person, size: 20, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'by ${book.authors.join(', ')}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // Publication year
                  if (book.firstPublishYear != null) ...[
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          'Published: ${book.firstPublishYear}',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // Subjects/Tags
                  if (book.subjects != null && book.subjects!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.local_offer, size: 20, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Subjects:',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: book.subjects!
                                    .take(10)
                                    .map((subject) => Chip(
                                          label: Text(
                                            subject,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                          backgroundColor: Colors.blue[50],
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  // Save/Unsave button
                  const SizedBox(height: 24),
                  if (state is BookDetailsLoaded)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isSaving ? null : () {
                          if (state.isSaved) {
                            context.read<BookDetailsBloc>().add(
                              DeleteBookEvent(book.key),
                            );
                          } else {
                            context.read<BookDetailsBloc>().add(
                              SaveBookEvent(book),
                            );
                          }
                        },
                        icon: Icon(
                          state.isSaved ? Icons.favorite : Icons.favorite_border,
                        ),
                        label: Text(
                          isSaving 
                              ? 'Processing...'
                              : state.isSaved 
                                  ? 'Remove from Favorites' 
                                  : 'Add to Favorites',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: state.isSaved ? Colors.red : null,
                          foregroundColor: state.isSaved ? Colors.white : null,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
