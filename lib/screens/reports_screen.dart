import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../database/hive_boxes.dart';
import '../services/dashboard_service.dart';
import '../services/export_service.dart';

class ReportsScreen extends StatefulWidget {
  final String businessId;
  const ReportsScreen({super.key, required this.businessId});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final dashboardService = DashboardService();
  String selectedPeriod = 'This Month';
  final periods = ['This Week', 'This Month', 'This Quarter', 'This Year', 'All Time'];
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final business = HiveBoxes.getBusinessBox().get(widget.businessId);

    return Scaffold(
      appBar: AppBar(
        title: Text('${business?.name} - Reports'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Period',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: periods.map((period) {
                        return FilterChip(
                          label: Text(period),
                          selected: selectedPeriod == period,
                          onSelected: (selected) {
                            setState(() {
                              selectedPeriod = period;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Summary Cards
            _buildSummaryCards(),

            const SizedBox(height: 16),

            // Inventory Value Chart
            _buildInventoryChart(),

            const SizedBox(height: 16),

            // Production Summary
            _buildProductionSummary(),

            const SizedBox(height: 16),

            // Top Ingredients Used
            _buildTopIngredients(),

            const SizedBox(height: 16),

            // Export Buttons
            _buildExportButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    final totalInventory = dashboardService.totalInventoryValue(widget.businessId);
    final products = HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == widget.businessId)
        .toList();

    final totalProducts = products.length;
    final lowStockCount = dashboardService.lowStockProducts(widget.businessId).length;

    // Calculate total production value
    double totalProductionValue = 0;
    final productions = dashboardService.productionHistory(widget.businessId);
    for (var production in productions) {
      totalProductionValue += production.totalCost;
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: [
        _buildSummaryCard(
          title: 'Inventory Value',
          value: 'GHS ${totalInventory.toStringAsFixed(2)}',
          icon: Icons.inventory,
          color: Colors.green,
        ),
        _buildSummaryCard(
          title: 'Products',
          value: totalProducts.toString(),
          icon: Icons.category,
          color: Colors.blue,
        ),
        _buildSummaryCard(
          title: 'Low Stock Items',
          value: lowStockCount.toString(),
          icon: Icons.warning,
          color: Colors.orange,
        ),
        _buildSummaryCard(
          title: 'Production Value',
          value: 'GHS ${totalProductionValue.toStringAsFixed(2)}',
          icon: Icons.factory,
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryChart() {
    // Get all products with their stock values
    final products = HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == widget.businessId)
        .toList();

    Map<String, double> productValues = {};

    for (var product in products) {
      final batches = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((b) => b.productId == product.id);

      double value = 0;
      for (var batch in batches) {
        value += batch.remainingQuantity * batch.unitCost;
      }

      if (value > 0) {
        productValues[product.name] = value;
      }
    }

    // Sort by value descending and take top 5
    final sortedEntries = productValues.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topProducts = sortedEntries.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Inventory Value by Product',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (topProducts.isEmpty)
              const Center(
                child: Text('No inventory data available'),
              )
            else
              ...topProducts.map((entry) {
                final percentage = (entry.value / productValues.values.fold(0, (a, b) => a + b)) * 100;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              style: const TextStyle(fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            'GHS ${entry.value.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildProductionSummary() {
    final productions = dashboardService.productionHistory(widget.businessId);

    // Group by recipe
    Map<String, Map<String, dynamic>> recipeStats = {};

    for (var production in productions) {
      final recipe = HiveBoxes.getRecipeBox().get(production.recipeId);
      if (recipe == null) continue;

      if (!recipeStats.containsKey(recipe.name)) {
        recipeStats[recipe.name] = {
          'quantity': 0,
          'cost':0,
          'count': 0,
        };
      }

      recipeStats[recipe.name]!['quantity'] += production.quantityProduced;
      recipeStats[recipe.name]!['cost'] += production.totalCost;
      recipeStats[recipe.name]!['count'] += 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Production Summary',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (recipeStats.isEmpty)
              const Center(
                child: Text('No production records'),
              )
            else
              Table(
                border: TableBorder.all(color: Colors.grey.shade300),
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey.shade100),
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Recipe', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Avg Cost', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  ...recipeStats.entries.map((entry) {
                    final avgCost = entry.value['cost'] / entry.value['count'];
                    return TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(entry.key),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(entry.value['quantity'].toString()),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text('GHS ${avgCost.toStringAsFixed(2)}'),
                        ),
                      ],
                    );
                  }),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopIngredients() {
    final ingredientUsage = dashboardService.ingredientUsage(widget.businessId);

    // Sort by usage descending
    final sortedEntries = ingredientUsage.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topIngredients = sortedEntries.take(10).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top 10 Ingredients Used',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (topIngredients.isEmpty)
              const Center(
                child: Text('No ingredient usage data'),
              )
            else
              ...topIngredients.map((entry) {
                final product = HiveBoxes.getProductBox().get(entry.key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product?.name ?? 'Unknown',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Text(
                        '${entry.value.toStringAsFixed(2)} ${product?.unit ?? ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildExportButtons() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Export Reports',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Implement CSV export
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('CSV export coming soon!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.insert_drive_file),
                    label: const Text('Export as CSV'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _exportPDF,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Export as PDF'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportPDF() async {
    setState(() => isLoading = true);
    try {
      if (kDebugMode) {
        print('Starting PDF export...');
      }
      final exportService = ExportService();
      await exportService.exportAsPDF(widget.businessId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF exported successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('PDF Export Error in ReportsScreen: $e');
      }
      if (kDebugMode) {
        print('Stack trace: $stackTrace');
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF export failed: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
}