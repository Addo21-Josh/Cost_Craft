import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/inventory_service.dart';

class AddProductScreen extends StatefulWidget {
  final String businessId;
  const AddProductScreen({super.key, required this.businessId});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final nameController = TextEditingController();
  final unitController = TextEditingController();
  final lowStockController = TextEditingController();
  final service = InventoryService();

  @override
  void dispose() {
    nameController.dispose();
    unitController.dispose();
    lowStockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Product Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: unitController,
              decoration: const InputDecoration(
                labelText: "Unit (kg, g, litre)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: lowStockController,
              decoration: const InputDecoration(
                labelText: "Low Stock Level",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty ||
                    unitController.text.isEmpty ||
                    lowStockController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill all fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  final lowStock = double.tryParse(lowStockController.text);
                  if (lowStock == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a valid number for low stock level'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  final newProduct = service.addProduct(
                    businessId: widget.businessId,
                    name: nameController.text,
                    unit: unitController.text,
                    lowStockLevel: lowStock,
                  );

                  if (kDebugMode) {
                    print('Product added: ${newProduct.name} with ID: ${newProduct.id}');
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Product added successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );

                  Navigator.pop(context, true);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
              child: const Text("Save Product"),
            )
          ],
        ),
      ),
    );
  }
}