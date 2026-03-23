// screens/production_screen.dart
import 'package:flutter/material.dart';
import '../database/hive_boxes.dart';
import '../models/recipe.dart';
import '../services/production_service.dart';
import '../services/recipe_service.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  final quantityController = TextEditingController();
  Recipe? selectedRecipe;
  final productionService = ProductionService();
  final recipeService = RecipeService();

  double? estimatedCost;
  bool isLoading = false;

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  Future<void> _updateEstimatedCost() async {
    if (selectedRecipe == null || quantityController.text.isEmpty) {
      setState(() => estimatedCost = null);
      return;
    }

    final quantity = int.tryParse(quantityController.text);
    if (quantity == null || quantity <= 0) {
      setState(() => estimatedCost = null);
      return;
    }

    setState(() => isLoading = true);
    try {
      final bulkCost = await recipeService.calculateBulkCost(selectedRecipe!.id, quantity);
      setState(() {
        estimatedCost = bulkCost['totalCost'];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        estimatedCost = null;
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipes = HiveBoxes.getRecipeBox().values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Production")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButton<Recipe>(
              hint: const Text("Select Recipe"),
              value: selectedRecipe,
              isExpanded: true,
              items: recipes.map((recipe) {
                return DropdownMenuItem(
                  value: recipe,
                  child: Text(recipe.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedRecipe = value;
                });
                _updateEstimatedCost();
              },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Quantity to Produce",
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _updateEstimatedCost(),
            ),

            if (estimatedCost != null) ...[
              const SizedBox(height: 20),
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Estimated Production Cost',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'GHS ${estimatedCost!.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                if (selectedRecipe == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a recipe')),
                  );
                  return;
                }

                final quantity = int.tryParse(quantityController.text);
                if (quantity == null || quantity <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid quantity')),
                  );
                  return;
                }

                setState(() => isLoading = true);
                try {
                  final success = await productionService.produceRecipe(
                    recipe: selectedRecipe!,
                    quantityProduced: quantity,
                  );

                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Production recorded successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pop(context, true);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Insufficient ingredients'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } finally {
                  setState(() => isLoading = false);
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
              child: isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text("Record Production"),
            ),
          ],
        ),
      ),
    );
  }
}