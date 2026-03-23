import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/business_provider.dart';

class AddBusinessScreen extends ConsumerStatefulWidget {
  const AddBusinessScreen({super.key});

  @override
  ConsumerState<AddBusinessScreen> createState() => _AddBusinessScreenState();
}

class _AddBusinessScreenState extends ConsumerState<AddBusinessScreen> {
  final nameController = TextEditingController();
  final typeController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    typeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Business"),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.pop(context, false);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Business Name",
                border: OutlineInputBorder(),
                hintText: "e.g., Nana Ama Bakery",
              ),
              autofocus: true,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: typeController,
              decoration: const InputDecoration(
                labelText: "Business Type",
                border: OutlineInputBorder(),
                hintText: "e.g., Bakery, Restaurant",
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                print("Add Business button pressed");

                if (nameController.text.isEmpty || typeController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill all fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  print("Getting business service...");
                  final service = ref.read(businessProvider);

                  print("Adding business: ${nameController.text}");
                  final newBusiness = service.addBusiness(
                    nameController.text.trim(),
                    typeController.text.trim(),
                  );

                  print("Business created with ID: ${newBusiness.id}");
                  print("Updating business list provider...");

                  // Update the business list
                  ref.read(businessListProvider.notifier).addBusiness(newBusiness);

                  print("Showing success message...");
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Business added successfully'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 1),
                    ),
                  );

                  print("Navigating back with result: true");
                  // Small delay to show success message
                  await Future.delayed(const Duration(milliseconds: 500));

                  if (mounted) {
                    Navigator.pop(context, true);
                  }
                } catch (e) {
                  print("Error adding business: $e");
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error adding business: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
              child: const Text("Save Business"),
            ),
          ],
        ),
      ),
    );
  }
}