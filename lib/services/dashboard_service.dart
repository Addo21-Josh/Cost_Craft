import '../database/hive_boxes.dart';
import '../models/product.dart';
//import '../models/purchase_batch.dart';
import '../models/production.dart';
//import '../models/recipe.dart';
//import '../models/recipe_ingredient.dart';

class DashboardService {

  // TOTAL INVENTORY VALUE
  double totalInventoryValue(String businessId) {

    final products = HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == businessId);

    double total = 0;

    for (var product in products) {

      final batches = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((b) => b.productId == product.id);

      for (var batch in batches) {
        total += batch.remainingQuantity * batch.unitCost;
      }
    }

    return total;
  }

  // LOW STOCK ALERTS
  List<Product> lowStockProducts(String businessId) {

    final products = HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == businessId)
        .toList();

    return products.where((p) {

      final totalStock = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((b) => b.productId == p.id)
          .fold<double>(0, (prev, b) => prev + b.remainingQuantity);

      return totalStock <= p.lowStockLevel;

    }).toList();
  }

  // PRODUCTION HISTORY (ALL TIME)
  List<Production> productionHistory(String businessId) {

    final recipes = HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == businessId)
        .toList();

    final recipeIds = recipes.map((r) => r.id).toList();

    return HiveBoxes.getProductionBox()
        .values
        .where((p) => recipeIds.contains(p.recipeId))
        .toList();
  }

  // INGREDIENT USAGE (MANUAL + RECIPE)
  Map<String, double> ingredientUsage(String businessId) {

    Map<String, double> usage = {};

    // Manual usage
    final manualUsage = HiveBoxes.getManualUsageBox().values;

    for (var m in manualUsage) {
      usage[m.productId] = (usage[m.productId] ?? 0) + m.quantityUsed;
    }

    // Recipe usage from production
    final recipes = HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == businessId);

    for (var recipe in recipes) {
      final ingredients = HiveBoxes.getRecipeIngredientBox()
          .values
          .where((i) => i.recipeId == recipe.id);

      final productions = HiveBoxes.getProductionBox()
          .values
          .where((p) => p.recipeId == recipe.id);

      for (var production in productions) {
        for (var ingredient in ingredients) {

          double used = ingredient.quantityRequired *
              production.quantityProduced;

          // apply wastage
          used += used * recipe.wastagePercent / 100;

          usage[ingredient.productId] = (usage[ingredient.productId] ?? 0) + used;
        }
      }
    }

    return usage;
  }

  // PROFIT PER RECIPE
  Map<String, double> recipeProfit(String businessId, Map<String, double> sellingPrices) {

    Map<String, double> profit = {};

    final recipes = HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == businessId);

    for (var recipe in recipes) {

      final productions = HiveBoxes.getProductionBox()
          .values
          .where((p) => p.recipeId == recipe.id);

      double totalProfit = 0;

      for (var production in productions) {

        double sellPrice = sellingPrices[recipe.id] ?? 0;

        double costPerUnit = production.totalCost / production.quantityProduced;

        totalProfit += (sellPrice - costPerUnit) * production.quantityProduced;
      }

      profit[recipe.name] = totalProfit;
    }

    return profit;
  }
}