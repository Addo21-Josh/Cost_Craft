import 'package:hive/hive.dart';

part 'manual_usage.g.dart';

@HiveType(typeId: 6)
class ManualUsage extends HiveObject {

  @HiveField(0)
  String productId;

  @HiveField(1)
  double quantityUsed;

  @HiveField(2)
  String reason;

  @HiveField(3)
  DateTime date;

  ManualUsage({
    required this.productId,
    required this.quantityUsed,
    required this.reason,
    required this.date,
  });
}