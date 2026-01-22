import 'package:flutter/material.dart';
import 'rental.dart';
import 'rentals_service.dart';

class RentalsScreen extends StatefulWidget {
  final Future<void> Function()? onBooksChanged;
  const RentalsScreen({super.key, this.onBooksChanged});

  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  final _service = RentalsService();
  late Future<List<Rental>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.myRentals();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _service.myRentals();
    });
  }

  Future<void> _returnBook(int rentalId) async {
    try {
      await _service.returnRental(rentalId);

      // Refresh books stock, but don't break the flow if it fails
      try {
        await widget.onBooksChanged?.call();
      } catch (_) {
        // ignore callback failure (return already succeeded)
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Returned')),
      );

      await _refresh(); // refresh rentals list too
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Return failed: $e')),
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Rentals')),
      body: FutureBuilder<List<Rental>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Failed to load rentals: ${snap.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: () => _refresh(), child: const Text('Retry')),
                ],
              ),
            );
          }

          final rentals = snap.data ?? [];
          if (rentals.isEmpty) {
            return const Center(child: Text('No active rentals'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              itemCount: rentals.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final r = rentals[i];
                final due = r.dueAt.toLocal().toString();
                return ListTile(
                  title: Text(r.bookTitle),
                  subtitle: Text('due: $due'),
                  trailing: ElevatedButton(
                    onPressed: () => _returnBook(r.rentalId),
                    child: const Text('Return'),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
