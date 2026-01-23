import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foodie_flutter/favorite_provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';

class DetailPage extends ConsumerStatefulWidget {
  const DetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<DetailPage> createState() => DetailPageState();
}

class DetailPageState extends ConsumerState<DetailPage> {
  late Future<RecipeDetail> _recipeDetailFuture;

  Future<RecipeDetail> _fetchRecipeDetail(String id) async {
    try {
      final url = Uri.parse(
        'https://www.themealdb.com/api/json/v1/1/lookup.php?i=$id',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> meals = data['meals'];
        final Map<String, dynamic> recipeDetail = Map<String, dynamic>.from(
          meals[0],
        );

        return RecipeDetail.fromJson(recipeDetail);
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

    _recipeDetailFuture = _fetchRecipeDetail(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    AsyncValue<List<String>> favoriteRecipes = ref.watch(favoriteProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Halaman Detail dari id ${widget.id}'),
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(favoriteProvider.notifier).toggleFavorite(widget.id),
            icon: Icon(
              favoriteRecipes.asData?.value.contains(widget.id) ?? false
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: favoriteRecipes.asData?.value.contains(widget.id) ?? false
                  ? Colors.pink
                  : null,
            ),
          ),
        ],
      ),
      body: FutureBuilder<RecipeDetail>(
        future: _recipeDetailFuture,
        builder: (BuildContext context, AsyncSnapshot<RecipeDetail> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final RecipeDetail recipeDetail = snapshot.data!;

            return SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CachedNetworkImage(
                    imageUrl: recipeDetail.photo,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.fitWidth,
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) =>
                        Center(child: Text('Terjadi error $error')),
                  ),
                  Padding(
                    padding: EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 14,
                      children: [
                        Text(
                          recipeDetail.name,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Text(
                          'Bahan-bahan:',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (
                              var i = 0;
                              i < recipeDetail.ingredients.length;
                              i++
                            )
                              Text('${i + 1}. ${recipeDetail.ingredients[i]}'),
                          ],
                        ),
                        Text(
                          'Instruksi:',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Text(recipeDetail.instructions),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return const Text('Data gagal didapatkan');
        },
      ),
    );
  }
}

class RecipeDetail {
  final String name;
  final String photo;
  final List<String> ingredients;
  final String instructions;

  const RecipeDetail({
    required this.name,
    required this.photo,
    required this.ingredients,
    required this.instructions,
  });

  factory RecipeDetail.fromJson(Map<String, dynamic> recipeDetail) {
    List<String> recipeIngredients = [];
    var counter = 1;
    while (true) {
      if (recipeDetail['strIngredient$counter']?.trim().isNotEmpty == true) {
        recipeIngredients.add(recipeDetail['strIngredient$counter']);
      } else {
        break;
      }
      counter++;
    }

    return RecipeDetail(
      name: recipeDetail['strMeal'],
      photo: recipeDetail['strMealThumb'],
      ingredients: recipeIngredients,
      instructions: recipeDetail['strInstructions'],
    );
  }
}
