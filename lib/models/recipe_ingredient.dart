import 'package:hive/hive.dart';

part 'recipe_ingredient.g.dart';

@HiveType(typeId: 4)
class RecipeIngredient extends HiveObject {

  @HiveField(0)
  String recipeId;

  @HiveField(1)
  String productId;

  @HiveField(2)
  double quantityRequired;

  @HiveField(3)
  String unit;

  RecipeIngredient({
    required this.recipeId,
    required this.productId,
    required this.quantityRequired,
    required this.unit,
  });
}