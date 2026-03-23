// services/recipe_service.dart
import 'package:uuid/uuid.dart';
import '../database/hive_boxes.dart';
import '../models/recipe.dart';
import '../models/recipe_ingredient.dart';

class RecipeService {
  final uuid = const Uuid();

  // Create a new recipe
  Recipe createRecipe({
    required String businessId,
    required String name,
    required double wastagePercent,
  }) {
    final box = HiveBoxes.getRecipeBox();

    final recipe = Recipe(
      id: uuid.v4(),
      businessId: businessId,
      name: name,
      wastagePercent: wastagePercent,
    );

    box.put(recipe.id, recipe);
    return recipe;
  }

  // Add ingredient to recipe
  RecipeIngredient addIngredient({
    required String recipeId,
    required String productId,
    required double quantity,
    required String unit,
  }) {
    final box = HiveBoxes.getRecipeIngredientBox();

    final ingredient = RecipeIngredient(
      recipeId: recipeId,
      productId: productId,
      quantityRequired: quantity,
      unit: unit,
    );

    box.add(ingredient);
    return ingredient;
  }

  // Get all ingredients for a recipe
  List<RecipeIngredient> getRecipeIngredients(String recipeId) {
    return HiveBoxes.getRecipeIngredientBox()
        .values
        .where((i) => i.recipeId == recipeId)
        .toList();
  }

  // Get all recipes for a business
  List<Recipe> getRecipes(String businessId) {
    return HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == businessId)
        .toList();
  }

  // Get recipe by ID
  Recipe? getRecipe(String recipeId) {
    return HiveBoxes.getRecipeBox().get(recipeId);
  }

  // Calculate cost for a recipe based on current inventory (FIFO)
  Future<Map<String, dynamic>> calculateRecipeCost(String recipeId) async {
    final recipe = getRecipe(recipeId);
    if (recipe == null) {
      throw Exception('Recipe not found');
    }

    final ingredients = getRecipeIngredients(recipeId);
    if (ingredients.isEmpty) {
      throw Exception('No ingredients added to this recipe');
    }

    double totalCost = 0;
    Map<String, Map<String, dynamic>> breakdown = {};
    bool hasInsufficientStock = false;
    String insufficientMessage = '';

    for (var ingredient in ingredients) {
      final product = HiveBoxes.getProductBox().get(ingredient.productId);
      if (product == null) continue;

      // Get all batches for this product with remaining stock
      final batches = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((b) => b.productId == ingredient.productId && b.remainingQuantity > 0)
          .toList()
        ..sort((a, b) => a.purchaseDate.compareTo(b.purchaseDate)); // FIFO

      double quantityNeeded = ingredient.quantityRequired;
      double ingredientCost = 0;
      List<Map<String, dynamic>> batchUsage = [];

      for (var batch in batches) {
        if (quantityNeeded <= 0) break;

        double fromBatch = quantityNeeded <= batch.remainingQuantity
            ? quantityNeeded
            : batch.remainingQuantity;

        double batchCost = fromBatch * batch.unitCost;
        ingredientCost += batchCost;

        batchUsage.add({
          'batchId': batch.id,
          'quantity': fromBatch,
          'unitCost': batch.unitCost,
          'cost': batchCost,
          'purchaseDate': batch.purchaseDate,
        });

        quantityNeeded -= fromBatch;
      }

      // Check if we have enough stock
      if (quantityNeeded > 0) {
        hasInsufficientStock = true;
        insufficientMessage = 'Insufficient stock for ${product.name}. Need ${ingredient.quantityRequired}${ingredient.unit}, but only have ${ingredient.quantityRequired - quantityNeeded}${ingredient.unit} available.';
        break;
      }

      breakdown[product.name] = {
        'productId': ingredient.productId,
        'quantity': ingredient.quantityRequired,
        'unit': ingredient.unit,
        'cost': ingredientCost,
        'batches': batchUsage,
      };

      totalCost += ingredientCost;
    }

    if (hasInsufficientStock) {
      throw Exception(insufficientMessage);
    }

    // Add wastage
    double wastageCost = totalCost * (recipe.wastagePercent / 100);
    totalCost += wastageCost;

    return {
      'recipeId': recipeId,
      'recipeName': recipe.name,
      'wastagePercent': recipe.wastagePercent,
      'totalCost': totalCost,
      'ingredientCost': totalCost - wastageCost,
      'wastageCost': wastageCost,
      'breakdown': breakdown,
    };
  }

  // Calculate cost for multiple units
  Future<Map<String, dynamic>> calculateBulkCost(String recipeId, int quantity) async {
    final singleCost = await calculateRecipeCost(recipeId);
    final totalCost = singleCost['totalCost'] * quantity;

    return {
      'recipeId': recipeId,
      'recipeName': singleCost['recipeName'],
      'quantity': quantity,
      'totalCost': totalCost,
      'costPerUnit': singleCost['totalCost'],
      'breakdown': singleCost['breakdown'],
    };
  }

  // Delete recipe and its ingredients
  void deleteRecipe(String recipeId) {
    // Delete all ingredients first
    final ingredients = getRecipeIngredients(recipeId);
    for (var ingredient in ingredients) {
      ingredient.delete();
    }

    // Then delete the recipe
    HiveBoxes.getRecipeBox().delete(recipeId);
  }
}