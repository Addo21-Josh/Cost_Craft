import 'package:hive/hive.dart';

part 'purchase_batch.g.dart';

@HiveType(typeId: 2)
class PurchaseBatch extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String productId;

  @HiveField(2)
  double quantityBought;

  @HiveField(3)
  double remainingQuantity;

  @HiveField(4)
  double totalCost;

  @HiveField(5)
  double unitCost;

  @HiveField(6)
  DateTime purchaseDate;

  PurchaseBatch({
    required this.id,
    required this.productId,
    required this.quantityBought,
    required this.remainingQuantity,
    required this.totalCost,
    required this.unitCost,
    required this.purchaseDate,
  });
}