
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/models/cart.dart';
import 'package:southsea_cinema/views/basket_view.dart';

void main() {
  const testMovie = Movie(
    id: '1',
    title: 'The Maze Runner',
    synopsis: 'A group of teenagers try to escape a maze.',
    ageRating: 'PG-13',
    screeningTime: '18:00',
    ticketPrice: 7.50,
    imagePath: 'assets/images/maze_runner.jpeg',
  );

  testWidgets('Basket screen displays correctly', (WidgetTester tester) async {
    final cart = Cart();

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(cart: cart),
      ),
    );

    expect(find.text('My Basket'), findsOneWidget);
  });

  testWidgets('Added movie appears in the basket', (WidgetTester tester) async {
    final cart = Cart();
    cart.addMovie(testMovie, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(cart: cart),
      ),
    );

    expect(find.text('The Maze Runner'), findsOneWidget);
  });

  testWidgets('Basket displays the correct ticket quantity',
      (WidgetTester tester) async {
    final cart = Cart();
    cart.addMovie(testMovie, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(cart: cart),
      ),
    );

    expect(find.textContaining('2'), findsWidgets);
    expect(cart.totalQuantity, 2);
  });

  testWidgets('Removing a movie empties the basket',
      (WidgetTester tester) async {
    final cart = Cart();
    cart.addMovie(testMovie, 2);

    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(cart: cart),
      ),
    );

    await tester.tap(find.text('REMOVE'));
    await tester.pumpAndSettle();

    expect(cart.items, isEmpty);
  });
}
