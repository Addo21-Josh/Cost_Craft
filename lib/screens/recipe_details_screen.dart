import 'package:flutter/material.dart';
import '../services/recipe_service.dart';
import '../database/hive_boxes.dart';
import '../models/recipe.dart';
import '../models/recipe_ingredient.dart';
import 'add_ingredient_screen.dart';

class RecipeDetailsScreen extends StatefulWidget {
  final String recipeId;
  const RecipeDetailsScreen({super.key, required this.recipeId});

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  final recipeService = RecipeService();
  Map<String, dynamic>? costCalculation;
  bool isLoading = false;
  List<RecipeIngredient> ingredients = [];

  @override
  void initState() {
    super.initState();
    _loadIngredients();
    _calculateCost();
  }

  void _loadIngredients() {
    setState(() {
      ingredients = recipeService.getRecipeIngredients(widget.recipeId);
    });
  }

  Future<void> _calculateCost() async {
    setState(() => isLoading = true);
    try {
      final cost = await recipeService.calculateRecipeCost(widget.recipeId);
      setState(() {
        costCalculation = cost;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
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
    final recipe = HiveBoxes.getRecipeBox().get(widget.recipeId);
    if (recipe == null) {
      return const Scaffold(
        body: Center(child: Text('Recipe not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _calculateCost,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recipe Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recipe Information',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Wastage: ${recipe.wastagePercent}%'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Cost Summary Card
            if (costCalculation != null && !isLoading) ...[
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Total Cost',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'GHS ${(costCalculation!['totalCost'] as double).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ingredients: GHS ${(costCalculation!['ingredientCost'] as double).toStringAsFixed(2)} | '
                            'Wastage: GHS ${(costCalculation!['wastageCost'] as double).toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Loading indicator
            if (isLoading)
              const Center(child: CircularProgressIndicator()),

            // Ingredients List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Ingredients',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddIngredientScreen(recipeId: widget.recipeId),
                      ),
                    );
                    if (result == true) {
                      _loadIngredients();
                      _calculateCost();
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (ingredients.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text('No ingredients added yet'),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: ingredients.length,
                itemBuilder: (context, index) {
                  final ingredient = ingredients[index];
                  final product = HiveBoxes.getProductBox().get(ingredient.productId);

                  // Get cost from calculation if available
                  double? ingredientCost;
                  if (costCalculation != null && !isLoading) {
                    final breakdown = costCalculation!['breakdown'] as Map<String, dynamic>?;
                    if (breakdown != null && product != null) {
                      final productBreakdown = breakdown[product.name];
                      if (productBreakdown != null) {
                        ingredientCost = productBreakdown['cost'] as double?;
                      }
                    }
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(product?.name ?? 'Unknown Product'),
                      subtitle: Text('${ingredient.quantityRequired} ${ingredient.unit}'),
                      trailing: ingredientCost != null
                          ? Text(
                        'GHS ${ingredientCost.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                          : null,
                    ),
                  );
                },
              ),

            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (costCalculation != null && !isLoading)
                        ? () {
                      _showCostBreakdown(context, costCalculation!);
                    }
                        : null,
                    icon: const Icon(Icons.pie_chart),
                    label: const Text('View Breakdown'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showBulkCostDialog(context, recipe);
                    },
                    icon: const Icon(Icons.calculate),
                    label: const Text('Bulk Cost'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCostBreakdown(BuildContext context, Map<String, dynamic> cost) {
    final breakdown = cost['breakdown'] as Map<String, dynamic>;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cost Breakdown'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              ...breakdown.entries.map((entry) {
                final ingredientData = entry.value as Map<String, dynamic>;
                final batches = ingredientData['batches'] as List<dynamic>;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text('Total: GHS ${(ingredientData['cost'] as double).toStringAsFixed(2)}'),
                        Text('Quantity: ${ingredientData['quantity']} ${ingredientData['unit']}'),
                        const SizedBox(height: 4),
                        const Text('Batches used:', style: TextStyle(fontSize: 12)),
                        ...batches.map((batch) {
                          final batchData = batch as Map<String, dynamic>;
                          return Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              '  • ${batchData['quantity']} units @ GHS ${(batchData['unitCost'] as double).toStringAsFixed(2)} = GHS ${(batchData['cost'] as double).toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showBulkCostDialog(BuildContext context, Recipe recipe) {
    final quantityController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bulk Cost Calculation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Number of units',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text);
              if (quantity == null || quantity <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid quantity')),
                );
                return;
              }

              Navigator.pop(context);

              try {
                final bulkCost = await recipeService.calculateBulkCost(widget.recipeId, quantity);

                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Cost for $quantity units'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Total: GHS ${(bulkCost['totalCost'] as double).toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text('Per unit: GHS ${(bulkCost['costPerUnit'] as double).toStringAsFixed(2)}'),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString())),
                );
              }
            },
            child: const Text('Calculate'),
          ),
        ],
      ),
    );
  }
}