import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'אפליקציית מתכונים',
      theme: ThemeData(primarySwatch: Colors.orange, useMaterial3: true),
      home: const RecipeHomePage(),
    );
  }
}

class RecipeHomePage extends StatefulWidget {
  const RecipeHomePage({super.key});

  @override
  State<RecipeHomePage> createState() => _RecipeHomePageState();
}

class _RecipeHomePageState extends State<RecipeHomePage> {
  final TextEditingController _controller = TextEditingController();
  List _recipes = [];
  bool _isLoading = false;

  Future<void> fetchRecipes(String mealType) async {
    if (mealType.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    final url =
        'https://www.themealdb.com/api/json/v1/1/search.php?s=$mealType'; // [cite: 11]

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _recipes = data['meals'] ?? [];
          _isLoading = false;
        });
      } else {
        throw Exception('שגיאה בטעינת הנתונים');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('נראה שיש בעיה בחיבור: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('ספר המתכונים שלי'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText:
                    'הקלידו סוג מאכל (באנגלית, למשל: chicken, meat, cake)', //
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                fetchRecipes(_controller.text);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
              child: const Text('חפש מתכונים ב-API'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _recipes.isEmpty
                  ? const Center(
                      child: Text('לא נמצאו מתכונים. נסו לחפש משהו אחר!'),
                    )
                  : ListView.builder(
                      itemCount: _recipes.length,
                      itemBuilder: (context, index) {
                        final recipe = _recipes[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: recipe['strMealThumb'] != null
                                ? Image.network(
                                    recipe['strMealThumb'],
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.fastfood),
                            title: Text(
                              recipe['strMeal'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(recipe['strCategory'] ?? ''),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                            ), // חץ שמראה שאפשר ללחוץ
                            // כאן אנחנו מגדירים מה קורה בלחיצה! [cite: 1]
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      RecipeDetailPage(recipe: recipe),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// מסך חדש: מסך פירוט המתכון שנפתח בלחיצה [cite: 1]
class RecipeDetailPage extends StatelessWidget {
  final Map recipe;

  const RecipeDetailPage({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    // פונקציית עזר קטנה כדי לאסוף את רשימת המרכיבים מתוך ה-API
    List<String> getIngredients() {
      List<String> ingredients = [];
      for (int i = 1; i <= 20; i++) {
        final ingredient = recipe['strIngredient$i'];
        final measure = recipe['strMeasure$i'];
        if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
          ingredients.add('${measure ?? ''} $ingredient'.trim());
        }
      }
      return ingredients;
    }

    final ingredientsList = getIngredients();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text(recipe['strMeal'] ?? 'פרטי המתכון'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // תמונה גדולה בראש המסך
            if (recipe['strMealThumb'] != null)
              Image.network(
                recipe['strMealThumb'],
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
              ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // שם המאכל והקטגוריה
                  Text(
                    recipe['strMeal'] ?? '',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'קטגוריה: ${recipe['strCategory'] ?? 'כללי'} | אזור: ${recipe['strArea'] ?? 'כללי'}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const Divider(height: 30),

                  // כותרת מרכיבים
                  const Text(
                    'מרכיבים:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // רשימת המרכיבים
                  ...ingredientsList.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Divider(height: 30),

                  // כותרת הוראות הכנה
                  const Text(
                    'הוראות הכנה:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // טקסט הוראות ההכנה
                  Text(
                    recipe['strInstructions'] ?? 'אין הוראות זמינות למתכון זה.',
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
