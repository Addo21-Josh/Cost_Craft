import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/hive_boxes.dart';
import '../models/product.dart';
import 'add_product_screen.dart';
import 'add_purchase_screen.dart';
import 'edit_product_screen.dart'; // We'll create this next

class ProductsScreen extends StatefulWidget {
  final String businessId;
  const ProductsScreen({super.key, required this.businessId});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  @override
  Widget build(BuildContext context) {
    final products = HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == widget.businessId)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddProductScreen(businessId: widget.businessId),
                ),
              ).then((_) => setState(() {}));
            },
            tooltip: 'Add Product',
          ),
        ],
      ),
      body: products.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'No products yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to add your first product',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddProductScreen(businessId: widget.businessId),
                  ),
                ).then((_) => setState(() {}));
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          final stock = HiveBoxes.getPurchaseBatchBox()
              .values
              .where((b) => b.productId == product.id)
              .fold<double>(0, (prev, b) => prev + b.remainingQuantity);

          final isLowStock = stock <= product.lowStockLevel;
          final hasPurchases = HiveBoxes.getPurchaseBatchBox()
              .values
              .any((b) => b.productId == product.id);

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: isLowStock ? Colors.orange.shade50 : null,
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: isLowStock ? Colors.orange : Colors.blue,
                child: Text(
                  product.name.isNotEmpty ? product.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                product.name,
                style: TextStyle(
                  fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                  color: isLowStock ? Colors.orange.shade900 : null,
                ),
              ),
              subtitle: Text('Stock: ${stock.toStringAsFixed(2)} ${product.unit}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLowStock)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(Icons.warning, color: Colors.orange),
                    ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editProduct(context, product);
                      } else if (value == 'delete') {
                        _confirmDelete(context, product, hasPurchases);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Product Details
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Unit:', style: TextStyle(fontWeight: FontWeight.bold)),
                                Text(product.unit),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Low Stock Alert:', style: TextStyle(fontWeight: FontWeight.bold)),
                                Text('${product.lowStockLevel} ${product.unit}'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Current Stock:', style: TextStyle(fontWeight: FontWeight.bold)),
                                Text(
                                  '${stock.toStringAsFixed(2)} ${product.unit}',
                                  style: TextStyle(
                                    color: isLowStock ? Colors.orange : Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddPurchaseScreen(productId: product.id),
                                  ),
                                ).then((_) => setState(() {}));
                              },
                              icon: const Icon(Icons.shopping_cart),
                              label: const Text('Record Purchase'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Purchase History
                      _buildPurchaseHistory(product.id),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _editProduct(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProductScreen(product: product),
      ),
    ).then((edited) {
      if (edited == true) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    });
  }

  void _confirmDelete(BuildContext context, Product product, bool hasPurchases) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${product.name}?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to delete this product?'),
            if (hasPurchases) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This product has purchase history. Deleting it will also delete all associated purchase records.',
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _deleteProduct(context, product),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _deleteProduct(BuildContext context, Product product) {
    try {
      // Delete associated purchase batches
      final purchases = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((b) => b.productId == product.id)
          .toList();

      for (var purchase in purchases) {
        purchase.delete();
      }

      // Delete associated manual usages
      final usages = HiveBoxes.getManualUsageBox()
          .values
          .where((u) => u.productId == product.id)
          .toList();

      for (var usage in usages) {
        usage.delete();
      }

      // Delete the product
      product.delete();

      Navigator.pop(context); // Close dialog
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.name} deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.pop(context); // Close dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting product: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildPurchaseHistory(String productId) {
    final batches = HiveBoxes.getPurchaseBatchBox()
        .values
        .where((b) => b.productId == productId)
        .toList()
      ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));

    if (batches.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text('No purchase history'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Purchase History:',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...batches.map((batch) {
          final isFullyUsed = batch.remainingQuantity == 0;
          return Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isFullyUsed ? Colors.grey.shade50 : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateFormat.format(batch.purchaseDate),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Qty: ${batch.quantityBought} @ GHS ${batch.unitCost.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isFullyUsed ? Colors.grey : Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${batch.remainingQuantity} left',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // Helper for date formatting
  final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
}