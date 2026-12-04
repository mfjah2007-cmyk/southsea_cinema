import 'package:southsea_cinema/models/movie.dart';

class BasketItem {
  final Movie movie;
  int quantity;

  BasketItem({
    required this.movie,
    required this.quantity,
  });

  double get totalPrice {
    return movie.ticketPrice * quantity;
  }
}

class Cart {
  final List<BasketItem> items = [];

  int get totalQuantity {
    int total = 0;

    for (BasketItem item in items) {
      total += item.quantity;
    }

    return total;
  }

  bool addMovie(Movie movie, int quantity) {
    if (totalQuantity + quantity > 5) {
      return false;
    }

    final existingIndex = items.indexWhere(
      (item) => item.movie.id == movie.id,
    );

    if (existingIndex != -1) {
      items[existingIndex].quantity += quantity;
    } else {
      items.add(
        BasketItem(
          movie: movie,
          quantity: quantity,
        ),
      );
    }

    return true;
  }

  double get totalPrice {
    double total = 0;

    for (BasketItem item in items) {
      total += item.totalPrice;
    }

    return total;
  }

  void removeMovie(int index) {
    items.removeAt(index);
  }

  void clearBasket() {
    items.clear();
  }
}