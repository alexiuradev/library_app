import '../../core/api_client.dart';
import 'book.dart';

class BooksService {
  Future<List<Book>> getBooks() async {
    final res = await ApiClient.dio.get('/books');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(Book.fromJson).toList();
  }
}
