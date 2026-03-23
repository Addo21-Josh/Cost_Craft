import '../database/hive_boxes.dart';
import '../models/manual_usage.dart';
import '../models/purchase_batch.dart';

class ManualUsageService {

  void recordUsage({
    required String productId,
    required double quantity,
    required String reason,
  }) {

    double remaining = quantity;

    final batches = HiveBoxes.getPurchaseBatchBox()
        .values
        .where((b) => b.productId == productId)
        .toList();

    batches.sort(
          (a, b) => a.purchaseDate.compareTo(b.purchaseDate),
    );

    for (var batch in batches) {

      if (remaining <= 0) break;

      double available = batch.remainingQuantity;

      if (available >= remaining) {

        batch.remainingQuantity -= remaining;
        batch.save();

        remaining = 0;

      } else {

        remaining -= available;

        batch.remainingQuantity = 0;
        batch.save();
      }
    }

    final usage = ManualUsage(
      productId: productId,
      quantityUsed: quantity,
      reason: reason,
      date: DateTime.now(),
    );

    HiveBoxes.getManualUsageBox().add(usage);
  }

}