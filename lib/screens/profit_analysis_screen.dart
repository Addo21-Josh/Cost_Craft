import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../database/hive_boxes.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';

class ProfitAnalysisScreen extends StatefulWidget {
  final String businessId;
  const ProfitAnalysisScreen({super.key, required this.businessId});

  @override
  State<ProfitAnalysisScreen> createState() => _ProfitAnalysisScreenState();
}

class _ProfitAnalysisScreenState extends State<ProfitAnalysisScreen> {
  final recipeService = RecipeService();
  Map<String, TextEditingController> priceControllers = {};
  Map<String, double> profits = {};
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializePriceControllers();
  }

  void _initializePriceControllers() {
    final recipes = HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == widget.businessId)
        .toList();

    for (var recipe in recipes) {
      priceControllers[recipe.id] = TextEditingController();
    }
  }

  Future<void> _calculateProfits() async {
    setState(() => isLoading = true);

    for (var entry in priceControllers.entries) {
      final recipeId = entry.key;
      final priceText = entry.value.text;

      if (priceText.isEmpty) continue;

      final sellingPrice = double.tryParse(priceText);
      if (sellingPrice == null || sellingPrice <= 0) continue;

      try {
        final productions = HiveBoxes.getProductionBox()
            .values
            .where((p) => p.recipeId == recipeId)
            .toList();

        double totalProfit = 0;

        for (var production in productions) {
          final costPerUnit = production.totalCost / production.quantityProduced;
          final profitPerUnit = sellingPrice - costPerUnit;
          totalProfit += profitPerUnit * production.quantityProduced;
        }

        profits[recipeId] = totalProfit;
      } catch (e) {
        if (kDebugMode) {
          print('Error calculating profit for recipe $recipeId: $e');
        }
      }
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final recipes = HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == widget.businessId)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profit Analysis'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.calculate),
            onPressed: _calculateProfits,
          ),
        ],
      ),
      body: recipes.isEmpty
          ? const Center(
        child: Text('No recipes found. Create recipes first.'),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Instructions Card
            Card(
              color: Colors.blue.shade50,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(Icons.info, color: Colors.blue),
                    SizedBox(height: 8),
                    Text(
                      'Enter your selling prices below to calculate profits for each recipe.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Recipe Profit Cards
            ...recipes.map((recipe) => _buildRecipeProfitCard(recipe)),

            const SizedBox(height: 16),

            // Summary Card
            if (profits.isNotEmpty) _buildProfitSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeProfitCard(Recipe recipe) {
    final controller = priceControllers[recipe.id] ?? TextEditingController();
    final profit = profits[recipe.id];

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              recipe.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Selling Price',
                      prefixText: 'GHS ',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (profit != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: profit >= 0 ? Colors.green.shade50 : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Profit',
                          style: TextStyle(
                            fontSize: 12,
                            color: profit >= 0 ? Colors.green : Colors.red,
                          ),
                        ),
                        Text(
                          'GHS ${profit.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: profit >= 0 ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfitSummary() {
    double totalProfit = 0;
    int profitableCount = 0;
    int lossCount = 0;

    profits.forEach((_, profit) {
      totalProfit += profit;
      if (profit >= 0) {
        profitableCount++;
      } else {
        lossCount++;
      }
    });

    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Profit Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  'Total Profit',
                  'GHS ${totalProfit.toStringAsFixed(2)}',
                  totalProfit >= 0 ? Colors.green : Colors.red,
                ),
                _buildSummaryItem(
                  'Profitable',
                  profitableCount.toString(),
                  Colors.green,
                ),
                _buildSummaryItem(
                  'Loss',
                  lossCount.toString(),
                  Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    for (var controller in priceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}