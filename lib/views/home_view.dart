import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/widgets/basket_button.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/models/cart.dart';

class HomeView extends StatelessWidget {
  final Cart cart;

  const HomeView({
    super.key,
    required this.cart,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final Cart _cart = Cart();

  @override
  Widget build(BuildContext context) {
    final moviesFuture = MovieRepository().getMovies();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          appTitle,
          style: cinemaHeaderStyle,
        ),
        backgroundColor: cinemaSurface,
        iconTheme: const IconThemeData(color: cinemaBrand),
        elevation: 0,
        actions: const [
          BasketButton(),
        ],
      ),
      drawer: const NavDrawer(),
      body: FutureBuilder<List<Movie>>(
        future: moviesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            debugPrint('Movie loading error: ${snapshot.error}');
            debugPrint('Stack trace: ${snapshot.stackTrace}');

            return Center(
              child: Text(
                'Unable to load movies: ${snapshot.error}',
              ),
            );
          }

          final movies = snapshot.data ?? [];

          if (movies.isEmpty) {
            return const Center(
              child: Text('No movies available.'),
            );
          }

          return ListView.builder(
            itemCount: movies.length,
            itemBuilder: (context, index) {
              return MovieCard(
                movie: movies[index],
                onBook: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MovieListing(
                        movie: movies[index],
                        cart: cart,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}