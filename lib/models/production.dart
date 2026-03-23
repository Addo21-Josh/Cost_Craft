import 'package:hive/hive.dart';

part 'production.g.dart';

@HiveType(typeId: 5)
class Production extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String recipeId;

  @HiveField(2)
  int quantityProduced;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  double totalCost;

  Production({
    required this.id,
    required this.recipeId,
    required this.quantityProduced,
    required this.date,
    required this.totalCost,
  });
}