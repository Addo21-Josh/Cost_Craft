// screens/add_purchase_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/inventory_service.dart';

class AddPurchaseScreen extends StatefulWidget {
  final String productId;
  const AddPurchaseScreen({super.key, required this.productId});

  @override
  State<AddPurchaseScreen> createState() => _AddPurchaseScreenState();
}

class _AddPurchaseScreenState extends State<AddPurchaseScreen> {
  final quantityController = TextEditingController();
  final costController = TextEditingController();
  final service = InventoryService();

  @override
  void dispose() {
    quantityController.dispose();
    costController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Record Purchase")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: "Quantity",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: costController,
              decoration: const InputDecoration(
                labelText: "Total Cost",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (quantityController.text.isEmpty || costController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill all fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  final quantity = double.tryParse(quantityController.text);
                  final cost = double.tryParse(costController.text);

                  if (quantity == null || cost == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter valid numbers'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  if (quantity <= 0 || cost <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Quantity and cost must be greater than 0'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  final newBatch = service.addPurchaseBatch(
                    productId: widget.productId,
                    quantity: quantity,
                    totalCost: cost,
                  );

                  if (kDebugMode) {
                    print('Purchase recorded: ${newBatch.quantityBought} units at GHS ${newBatch.unitCost}/unit');
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Purchase recorded successfully'),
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
              child: const Text("Save Purchase"),
            )
          ],
        ),
      ),
    );
  }
}