import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Foodie',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: .fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),

        //APPBAR
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          titleMedium: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),

          bodyMedium: TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ),
      home: const HomePage(title: 'Foodie Home Page'),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});

  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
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
                  child: RecipeCard(recipe: recipe),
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
  const RecipeCard({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        print('Kartu ${recipe.name} ditekan!');
      },
      child: Card(
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        child: Column(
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
  const Recipe({required this.name, required this.photo});

  factory Recipe.fromJson(Map<String, dynamic> recipe) {
    return Recipe(name: recipe['strMeal'], photo: recipe['strMealThumb']);
  }

  final String name;
  final String photo;
}
