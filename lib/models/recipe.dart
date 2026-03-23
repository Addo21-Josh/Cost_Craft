import 'package:hive/hive.dart';

part 'recipe.g.dart';

@HiveType(typeId: 3)
class Recipe extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String businessId;

  @HiveField(2)
  String name;

  @HiveField(3)
  double wastagePercent;

  Recipe({
    required this.id,
    required this.businessId,
    required this.name,
    required this.wastagePercent,
  });
}