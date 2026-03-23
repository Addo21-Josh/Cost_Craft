import 'package:hive/hive.dart';

import '../models/business.dart';
import '../models/product.dart';
import '../models/purchase_batch.dart';
import '../models/recipe.dart';
import '../models/recipe_ingredient.dart';
import '../models/production.dart';
import '../models/manual_usage.dart';
import '../models/user.dart';



class HiveBoxes {

  static Box<Business> getBusinessBox() =>
      Hive.box<Business>('businessBox');

  static Box<Product> getProductBox() =>
      Hive.box<Product>('productBox');

  static Box<PurchaseBatch> getPurchaseBatchBox() =>
      Hive.box<PurchaseBatch>('purchaseBatchBox');

  static Box<Recipe> getRecipeBox() =>
      Hive.box<Recipe>('recipeBox');

  static Box<RecipeIngredient> getRecipeIngredientBox() =>
      Hive.box<RecipeIngredient>('recipeIngredientBox');

  static Box<Production> getProductionBox() =>
      Hive.box<Production>('productionBox');

  static Box<ManualUsage> getManualUsageBox() =>
      Hive.box<ManualUsage>('manualUsageBox');

  static Box<User> getUserBox() => Hive.box<User>('userBox');
  static Box<String> getSessionBox() => Hive.box<String>('sessionBox');
}