// screens/add_ingredient_screen.dart
import 'package:flutter/material.dart';
import '../services/recipe_service.dart';
import '../database/hive_boxes.dart';
import '../models/product.dart';

class AddIngredientScreen extends StatefulWidget {
  final String recipeId;
  const AddIngredientScreen({super.key, required this.recipeId});

  @override
  State<AddIngredientScreen> createState() => _AddIngredientScreenState();
}

class _AddIngredientScreenState extends State<AddIngredientScreen> {
  Product? selectedProduct;
  final quantityController = TextEditingController();
  final unitController = TextEditingController();
  final service = RecipeService();

  @override
  void dispose() {
    quantityController.dispose();
    unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get products from all businesses (or filter by business if needed)
    final products = HiveBoxes.getProductBox().values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Add Ingredient")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButton<Product>(
              hint: const Text("Select Product"),
              value: selectedProduct,
              isExpanded: true,
              items: products.map((product) {
                return DropdownMenuItem(
                  value: product,
                  child: Text('${product.name} (${product.unit})'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedProduct = value;
                  // Auto-fill unit from product
                  if (value != null) {
                    unitController.text = value.unit;
                  }
                });
              },
            ),
            const SizedBox(height: 15),
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: "Quantity Required",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: unitController,
              decoration: const InputDecoration(
                labelText: "Unit",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (selectedProduct == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please select a product'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                if (quantityController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter quantity'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final quantity = double.tryParse(quantityController.text);
                if (quantity == null || quantity <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid quantity'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  service.addIngredient(
                    recipeId: widget.recipeId,
                    productId: selectedProduct!.id,
                    quantity: quantity,
                    unit: unitController.text,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ingredient added successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );

                  Navigator.pop(context, true);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
              child: const Text("Save Ingredient"),
            )
          ],
        ),
      ),
    );
  }
}