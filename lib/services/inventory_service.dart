import 'package:uuid/uuid.dart';

import '../database/hive_boxes.dart';
import '../models/product.dart';
import '../models/purchase_batch.dart';

class InventoryService {
  final uuid = const Uuid();

  // ADD PRODUCT
  Product addProduct({
    required String businessId,
    required String name,
    required String unit,
    required double lowStockLevel,
  }) {
    final box = HiveBoxes.getProductBox();

    final product = Product(
      id: uuid.v4(),
      businessId: businessId,
      name: name,
      unit: unit,
      lowStockLevel: lowStockLevel,
    );

    // Use put() instead of add() to store with custom ID
    box.put(product.id, product);
    return product;
  }

  // RECORD PURCHASE
  PurchaseBatch addPurchaseBatch({
    required String productId,
    required double quantity,
    required double totalCost,
  }) {
    final box = HiveBoxes.getPurchaseBatchBox();

    final unitCost = totalCost / quantity;

    final batch = PurchaseBatch(
      id: uuid.v4(),
      productId: productId,
      quantityBought: quantity,
      remainingQuantity: quantity,
      totalCost: totalCost,
      unitCost: unitCost,
      purchaseDate: DateTime.now(),
    );

    // Use put() instead of add() to store with custom ID
    box.put(batch.id, batch);
    return batch;
  }

  // GET PRODUCTS FOR BUSINESS
  List<Product> getProducts(String businessId) {
    return HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == businessId)
        .toList();
  }

  // GET SINGLE PRODUCT
  Product? getProduct(String productId) {
    return HiveBoxes.getProductBox().get(productId);
  }

  // CALCULATE TOTAL STOCK
  double getProductStock(String productId) {
    final batches = HiveBoxes.getPurchaseBatchBox()
        .values
        .where((b) => b.productId == productId);

    double total = 0;
    for (var batch in batches) {
      total += batch.remainingQuantity;
    }
    return total;
  }

  // GET PURCHASE BATCHES FOR A PRODUCT
  List<PurchaseBatch> getPurchaseBatches(String productId) {
    return HiveBoxes.getPurchaseBatchBox()
        .values
        .where((b) => b.productId == productId)
        .toList()
      ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate)); // Most recent first
  }

  // DELETE PRODUCT
  void deleteProduct(String productId) {
    // First check if there are any purchase batches
    final hasBatches = HiveBoxes.getPurchaseBatchBox()
        .values
        .any((b) => b.productId == productId);

    if (hasBatches) {
      throw Exception('Cannot delete product with purchase history');
    }

    HiveBoxes.getProductBox().delete(productId);
  }
}