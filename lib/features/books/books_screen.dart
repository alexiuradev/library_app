import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'book.dart';
import 'book_service.dart';
import '../rentals/rentals_screen.dart';
import '../rentals/rentals_service.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _booksService = BooksService();
  final _rentalsService = RentalsService();

  List<Book> _books = [];
  Set<int> _rentedBookIds = {};

  bool _loading = true;
  Object? _error;

  // prevent double-tap / parallel rent calls for the same book
  final Set<int> _rentingBookIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Load in parallel
      final results = await Future.wait([
        _booksService.getBooks(),
        _rentalsService.myRentals(),
      ]);

      final books = results[0] as List<Book>;
      final rentals = results[1] as List<dynamic>; // rentals are typed in service; keep safe here

      final rentedIds = rentals
          .map((r) => (r as dynamic).bookId as int)
          .toSet();

      if (!mounted) return;
      setState(() {
        _books = books;
        _rentedBookIds = rentedIds;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _rent(Book book) async {
    if (_rentingBookIds.contains(book.id)) return;

    setState(() => _rentingBookIds.add(book.id));

    try {
      await _rentalsService.rentBook(book.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Rented "${book.title}"')),
      );

      // Optimistic UI update (so you immediately see stock change)
      setState(() {
        _rentedBookIds.add(book.id);
        _books = _books.map((b) {
          if (b.id != book.id) return b;
          final newAvail = (b.availableCopies > 0) ? b.availableCopies - 1 : 0;
          return b.copyWith(availableCopies: newAvail);
        }).toList();
      });

      // Re-sync with backend (source of truth)
      await _load();
    } on DioException catch (e) {
      if (!mounted) return;

      final status = e.response?.statusCode;
      final data = e.response?.data;

      String msg = 'Rent failed';
      if (data is String && data.isNotEmpty) msg = data;
      if (data is Map && data['message'] is String) msg = data['message'] as String;

      if (status == 401) msg = 'Session expired. Please login again.';
      if (status == 403) msg = 'Not allowed (check login role).';

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Rent failed: $e')),
      );
    } finally {
      if (!mounted) return;
      setState(() => _rentingBookIds.remove(book.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Books'),
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment),
            tooltip: 'My rentals',
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RentalsScreen(onBooksChanged: _load),
                ),
              );
              // Do NOT refresh here; the callback refreshes while Rentals is open.
            },
          ),
        ],
      ),
      body: _loading && _books.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Failed to load books: $_error'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _load,
              child: const Text('Retry'),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _load,
        child: ListView.separated(
          itemCount: _books.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final b = _books[i];
            final alreadyRented = _rentedBookIds.contains(b.id);
            final rentingNow = _rentingBookIds.contains(b.id);

            final canRent = b.availableCopies > 0 && !alreadyRented && !rentingNow;

            return ListTile(
              title: Text(b.title),
              subtitle: Text(
                '${b.authorName} • ISBN ${b.isbn}'
                    '${b.publicationYear != null ? ' • ${b.publicationYear}' : ''}',
              ),
              trailing: ElevatedButton(
                onPressed: canRent ? () => _rent(b) : null,
                child: Text(
                  rentingNow
                      ? '...'
                      : alreadyRented
                      ? 'Rented'
                      : 'Rent (${b.availableCopies})',
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
