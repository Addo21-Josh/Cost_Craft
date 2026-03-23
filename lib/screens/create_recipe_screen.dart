import 'package:flutter/material.dart';
import '../services/recipe_service.dart';

class CreateRecipeScreen extends StatefulWidget {

  final String businessId;

  const CreateRecipeScreen({super.key, required this.businessId});

  @override
  State<CreateRecipeScreen> createState() =>
      _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {

  final nameController = TextEditingController();
  final wastageController = TextEditingController();

  final service = RecipeService();

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Create Recipe")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            TextField(
              controller: nameController,
              decoration:
              const InputDecoration(labelText: "Recipe Name"),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: wastageController,
              decoration:
              const InputDecoration(labelText: "Wastage %"),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {

                service.createRecipe(
                  businessId: widget.businessId,
                  name: nameController.text,
                  wastagePercent:
                  double.parse(wastageController.text),
                );

                Navigator.pop(context);
              },
              child: const Text("Save Recipe"),
            )
          ],
        ),
      ),
    );
  }
}