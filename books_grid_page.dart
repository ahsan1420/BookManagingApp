import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/api_client.dart';
import '../services/book_service.dart';
import 'book_detail_page.dart';

class BooksGridPage extends StatefulWidget {
  const BooksGridPage({super.key});

  @override
  State<BooksGridPage> createState() => _BooksGridPageState();
}

class _BooksGridPageState extends State<BooksGridPage> {
  final BookService _books = BookService(ApiClient());
  late Future<List<Book>> _future;

  @override
  void initState() {
    super.initState();
    _future = _books.fetchBooks();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _books.fetchBooks();
    });
  }

  Future<void> _deleteBook(Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text('Are you sure you want to delete "${book.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _books.deleteBook(book.id);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${book.title} deleted successfully')),
        );
        _refresh();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete book')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Book>>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final books = snapshot.data!;
        if (books.isEmpty) return const Center(child: Text('No books yet'));
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) {
            final book = books[index];
            return Material(
              color: Colors.white,
              elevation: 2,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () async {
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => BookDetailPage(book: book)),
                  );
                  // If the book was deleted, refresh the grid
                  if (result == true) {
                    _refresh();
                  }
                },
                onLongPress: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => Container(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.delete, color: Colors.red),
                            title: const Text('Delete Book'),
                            onTap: () {
                              Navigator.of(context).pop();
                              _deleteBook(book);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: Stack(
                  children: [
                    // Cover image fills the tile
                    Positioned.fill(
                      child: book.coverUrl != null && book.coverUrl!.isNotEmpty
                          ? FadeInImage.assetNetwork(
                              placeholder: 'assets/images/got.jpg',
                              image: book.coverUrl!,
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              'assets/images/got.jpg',
                              fit: BoxFit.cover,
                            ),
                    ),
                    // Gradient overlay for text readability
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 90,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black54, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                    // Title & author
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            book.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Top-right action icon with subtle background
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: const Icon(
                          Icons.bookmark_border,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
