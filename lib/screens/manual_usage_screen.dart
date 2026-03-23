import 'package:flutter/material.dart';

import '../database/hive_boxes.dart';
import '../models/product.dart';
import '../services/manual_usage_service.dart';

class ManualUsageScreen extends StatefulWidget {

  const ManualUsageScreen({super.key});

  @override
  State<ManualUsageScreen> createState() =>
      _ManualUsageScreenState();
}

class _ManualUsageScreenState
    extends State<ManualUsageScreen> {

  Product? selectedProduct;

  final quantityController = TextEditingController();
  final reasonController = TextEditingController();

  final service = ManualUsageService();

  @override
  Widget build(BuildContext context) {

    final products =
    HiveBoxes.getProductBox().values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Manual Usage")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            DropdownButton<Product>(
              hint: const Text("Select Product"),
              value: selectedProduct,
              isExpanded: true,

              items: products.map((product) {

                return DropdownMenuItem(
                  value: product,
                  child: Text(product.name),
                );

              }).toList(),

              onChanged: (value) {

                setState(() {
                  selectedProduct = value;
                });

              },
            ),

            const SizedBox(height: 20),

            TextField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: "Quantity Used",
              ),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: "Reason",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {

                if (selectedProduct == null) return;

                service.recordUsage(
                  productId: selectedProduct!.id,
                  quantity:
                  double.parse(quantityController.text),
                  reason: reasonController.text,
                );

                Navigator.pop(context);
              },

              child: const Text("Save Usage"),
            )
          ],
        ),
      ),
    );
  }
}