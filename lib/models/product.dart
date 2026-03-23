import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 1)
class Product extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String businessId;

  @HiveField(2)
  String name;

  @HiveField(3)
  String unit;

  @HiveField(4)
  double lowStockLevel;

  Product({
    required this.id,
    required this.businessId,
    required this.name,
    required this.unit,
    required this.lowStockLevel,
  });
}