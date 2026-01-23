import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foodie_flutter/favorite_provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'detail_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, required this.title});

  final String title;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late Future<List<Recipe>> _recipesFuture;

  Future<List<Recipe>> _fetchRecipes() async {
    try {
      final url = Uri.parse(
        'http://www.themealdb.com/api/json/v1/1/filter.php?c=Seafood',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> meals = data['meals'];
        final List<Recipe> recipes = meals
            .map((recipe) => Recipe.fromJson(recipe))
            .toList();

        return recipes;
      } else {
        throw Exception('Terjadi Kendala, status code: $response.statusCode');
      }
    } catch (e) {
      throw Exception('Gagal mengambil resep: $e');
    }
  }

  @override
  void initState() {
    super.initState();

    _recipesFuture = _fetchRecipes();
  }

  @override
  Widget build(BuildContext context) {
    AsyncValue<List<String>> asyncFavoriteRecipes = ref.watch(favoriteProvider);
    List<String> favoriteRecipes = asyncFavoriteRecipes.asData?.value ?? [];

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text(widget.title)),
      body: FutureBuilder<List<Recipe>>(
        future: _recipesFuture,

        builder: (BuildContext context, AsyncSnapshot<List<Recipe>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: $snapshot.error'));
          } else if (snapshot.hasData) {
            final List<Recipe> recipes = snapshot.data!;

            return ListView.builder(
              itemCount: recipes.length,
              itemBuilder: (BuildContext context, int index) {
                final Recipe recipe = recipes[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: RecipeCard(
                    recipe: recipe,
                    isFavorite: favoriteRecipes.contains(recipe.id),
                  ),
                );
              },
            );
          } else {
            return const Text('Tidak ada data');
          }
        },
      ),
    );
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe, required this.isFavorite});

  final Recipe recipe;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => DetailPage(id: recipe.id)),
        );
      },
      child: Card(
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: recipe.photo,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => Text('error: $error'),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 30,
                    color: isFavorite ? Colors.pink : null,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                recipe.name,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Recipe {
  const Recipe({required this.name, required this.photo, required this.id});

  factory Recipe.fromJson(Map<String, dynamic> recipe) {
    return Recipe(
      name: recipe['strMeal'],
      photo: recipe['strMealThumb'],
      id: recipe['idMeal'],
    );
  }

  final String name;
  final String photo;
  final String id;
}
