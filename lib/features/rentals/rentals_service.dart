import '../../core/api_client.dart';
import 'rental.dart';

class RentalsService {
  Future<List<Rental>> myRentals() async {
    final res = await ApiClient.dio.get('/rentals/me');
    final list = (res.data as List).cast<dynamic>();
    return list
        .map((e) => Rental.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<void> rentBook(int bookId) async {
    await ApiClient.dio.post('/rentals/books/$bookId');
  }

  Future<void> returnRental(int rentalId) async {
    await ApiClient.dio.post('/rentals/$rentalId/return');
  }
}
