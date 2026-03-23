// screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../database/hive_boxes.dart';
import '../models/business.dart';
import '../services/settings_service.dart';
import '../services/export_service.dart';

class SettingsScreen extends StatefulWidget {
  final String businessId;

  const SettingsScreen({super.key, required this.businessId});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Business business;
  final nameController = TextEditingController();
  final typeController = TextEditingController();
  String selectedCurrency = 'GHS';
  bool isLoading = false;

  final List<String> currencies = [
    'GHS',
    'USD',
    'EUR',
    'GBP',
    'NGN',
    'KES',
    'ZAR',
    'XOF'
  ];

  @override
  void initState() {
    super.initState();
    business = HiveBoxes.getBusinessBox().get(widget.businessId)!;
    nameController.text = business.name;
    typeController.text = business.type;
    _loadCurrency();
  }

  Future<void> _loadCurrency() async {
    final currency = await SettingsService.getDefaultCurrency();
    setState(() {
      selectedCurrency = currency;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    typeController.dispose();
    super.dispose();
  }

  Future<void> _exportData() async {
    setState(() => isLoading = true);
    try {
      final exportService = ExportService();
      await exportService.exportAsJson(widget.businessId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('JSON backup created successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Backup failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _exportAsCSV() async {
    setState(() => isLoading = true);
    try {
      final exportService = ExportService();
      await exportService.exportAsCSV(widget.businessId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV exported successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('CSV export failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Business Settings
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Business Settings',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Business Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: typeController,
                    decoration: const InputDecoration(
                      labelText: 'Business Type',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _updateBusiness,
                    child: const Text('Update Business Info'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Currency Settings
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Currency Settings',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCurrency,
                    decoration: const InputDecoration(
                      labelText: 'Default Currency',
                      border: OutlineInputBorder(),
                    ),
                    items: currencies.map((currency) {
                      return DropdownMenuItem(
                        value: currency,
                        child: Text(currency),
                      );
                    }).toList(),
                    onChanged: (value) async {
                      if (value != null) {
                        setState(() {
                          selectedCurrency = value;
                        });
                        await SettingsService.setDefaultCurrency(value);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Currency changed to $value'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Data Management
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data Management',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(Icons.backup, color: Colors.blue),
                    title: const Text('Backup Data'),
                    subtitle: const Text('Export all data to JSON file'),
                    onTap: _exportData,
                  ),
                  const Divider(),
                  ListTile(
                    leading:
                    const Icon(Icons.insert_drive_file, color: Colors.green),
                    title: const Text('Export as CSV'),
                    subtitle:
                    const Text('Export for spreadsheet software'),
                    onTap: _exportAsCSV,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.delete_forever,
                        color: Colors.red),
                    title: const Text('Clear All Data'),
                    subtitle: const Text('Delete all business data'),
                    onTap: _showDeleteConfirmation,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // App Settings
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'App Settings',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(Icons.info, color: Colors.blue),
                    title: const Text('Version'),
                    subtitle: const Text('1.0.0'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.code, color: Colors.purple),
                    title: const Text('Developer'),
                    subtitle: const Text('CostCraft Team'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // About
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'CostCraft',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'A production cost management system for small businesses',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.share),
                        onPressed: () {
                          // You can keep this general app share if desired
                          // Share.share('Check out CostCraft - Production Cost Management App');
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _updateBusiness() {
    if (nameController.text.trim().isEmpty || typeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    business.name = nameController.text.trim();
    business.type = typeController.text.trim();
    business.save();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Business updated successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Data?'),
        content: const Text(
          'This will permanently delete all products, purchases, recipes, and production records for this business. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _deleteAllData,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _deleteAllData() {
    // Delete production records
    final productions = HiveBoxes.getProductionBox()
        .values
        .where((p) {
      final recipe = HiveBoxes.getRecipeBox().get(p.recipeId);
      return recipe?.businessId == widget.businessId;
    })
        .toList();

    for (var production in productions) {
      production.delete();
    }

    // Delete recipe ingredients + recipes
    final recipes = HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == widget.businessId)
        .toList();

    for (var recipe in recipes) {
      final ingredients = HiveBoxes.getRecipeIngredientBox()
          .values
          .where((i) => i.recipeId == recipe.id)
          .toList();
      for (var ingredient in ingredients) {
        ingredient.delete();
      }
      recipe.delete();
    }

    // Delete purchase batches + products
    final products = HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == widget.businessId)
        .toList();

    for (var product in products) {
      final batches = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((b) => b.productId == product.id)
          .toList();
      for (var batch in batches) {
        batch.delete();
      }
      product.delete();
    }

    // Delete manual usage records
    final manualUsages = HiveBoxes.getManualUsageBox()
        .values
        .where((u) {
      final product = HiveBoxes.getProductBox().get(u.productId);
      return product?.businessId == widget.businessId;
    })
        .toList();

    for (var usage in manualUsages) {
      usage.delete();
    }

    Navigator.pop(context); // close dialog
    Navigator.pop(context); // return to previous screen (business selector?)

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All data deleted successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }
}