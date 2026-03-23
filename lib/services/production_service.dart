import 'package:uuid/uuid.dart';
import '../database/hive_boxes.dart';
import '../models/production.dart';
import '../models/recipe.dart';


class ProductionService {
  final uuid = const Uuid();

  Future<bool> produceRecipe({
    required Recipe recipe,
    required int quantityProduced,
  }) async {
    // Get all ingredients for this recipe
    final ingredients = HiveBoxes.getRecipeIngredientBox()
        .values
        .where((i) => i.recipeId == recipe.id)
        .toList();

    // Calculate required quantities with wastage
    Map<String, double> requiredQuantities = {};
    for (var ingredient in ingredients) {
      double required = ingredient.quantityRequired * quantityProduced;
      // Add wastage
      required += required * recipe.wastagePercent / 100;
      requiredQuantities[ingredient.productId] = required;
    }

    // Check if we have enough stock
    if (!_hasEnoughStock(requiredQuantities)) {
      return false;
    }

    // Deduct from inventory
    double totalCost = 0;
    for (var entry in requiredQuantities.entries) {
      totalCost += _consumeFromInventory(entry.key, entry.value);
    }

    // Create production record
    final production = Production(
      id: uuid.v4(),
      recipeId: recipe.id,
      quantityProduced: quantityProduced,
      date: DateTime.now(),
      totalCost: totalCost,
    );

    HiveBoxes.getProductionBox().put(production.id, production);
    return true;
  }

  bool _hasEnoughStock(Map<String, double> requiredQuantities) {
    for (var entry in requiredQuantities.entries) {
      final available = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((b) => b.productId == entry.key)
          .fold<double>(0, (prev, b) => prev + b.remainingQuantity);

      if (available < entry.value) {
        return false;
      }
    }
    return true;
  }

  double _consumeFromInventory(String productId, double quantityNeeded) {
    double remaining = quantityNeeded;
    double totalCost = 0;

    final batches = HiveBoxes.getPurchaseBatchBox()
        .values
        .where((b) => b.productId == productId && b.remainingQuantity > 0)
        .toList()
      ..sort((a, b) => a.purchaseDate.compareTo(b.purchaseDate)); // FIFO

    for (var batch in batches) {
      if (remaining <= 0) break;

      double available = batch.remainingQuantity;
      double used = available >= remaining ? remaining : available;

      batch.remainingQuantity -= used;
      batch.save();

      totalCost += used * batch.unitCost;
      remaining -= used;
    }

    return totalCost;
  }
}