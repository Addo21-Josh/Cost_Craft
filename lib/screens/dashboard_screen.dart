// screens/dashboard_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/dashboard_service.dart';
import '../database/hive_boxes.dart';
import '../models/product.dart';
import 'add_product_screen.dart';
import 'add_purchase_screen.dart';
import 'create_recipe_screen.dart';
import 'production_screen.dart';
import 'manual_usage_screen.dart';
import 'recipe_details_screen.dart';
import 'products_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'search_screen.dart';
import 'profit_analysis_screen.dart'; // Add this import

class DashboardScreen extends StatelessWidget {
  final String businessId;
  const DashboardScreen({super.key, required this.businessId});

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      print("DashboardScreen building with businessId: $businessId");
    }

    final dashboardService = DashboardService();

    // Get business details
    final business = HiveBoxes.getBusinessBox().get(businessId);

    if (business == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Error"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: Text("Business not found"),
        ),
      );
    }

    // Fetch dashboard data
    final totalInventory = dashboardService.totalInventoryValue(businessId);
    final lowStock = dashboardService.lowStockProducts(businessId);
    final productionHistory = dashboardService.productionHistory(businessId);
    final ingredientUsage = dashboardService.ingredientUsage(businessId);

    return Scaffold(
      appBar: AppBar(
        title: Text(business.name),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => DashboardScreen(businessId: businessId),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Stats Widget
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.blue.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Products',
                        HiveBoxes.getProductBox()
                            .values
                            .where((p) => p.businessId == businessId)
                            .length
                            .toString(),
                        Icons.category,
                      ),
                      _buildStatItem(
                        'Recipes',
                        HiveBoxes.getRecipeBox()
                            .values
                            .where((r) => r.businessId == businessId)
                            .length
                            .toString(),
                        Icons.restaurant_menu,
                      ),
                      _buildStatItem(
                        'Productions',
                        dashboardService.productionHistory(businessId).length.toString(),
                        Icons.factory,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white54),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Low Stock',
                        dashboardService.lowStockProducts(businessId).length.toString(),
                        Icons.warning,
                      ),
                      _buildStatItem(
                        'Inventory',
                        'GHS ${totalInventory.toStringAsFixed(0)}',
                        Icons.inventory,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Quick Actions Grid
            const Text(
              "Quick Actions",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3, // Changed from 2 to 3
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.9, // Adjust for better appearance
              children: [
                _buildActionCard(
                  context,
                  icon: Icons.inventory,
                  label: 'Add Product',
                  color: Colors.orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddProductScreen(businessId: businessId),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.shopping_cart,
                  label: 'Record Purchase',
                  color: Colors.green,
                  onTap: () {
                    _showProductSelectionDialog(context);
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.restaurant_menu,
                  label: 'Create Recipe',
                  color: Colors.purple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreateRecipeScreen(businessId: businessId),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.factory,
                  label: 'Production',
                  color: Colors.red,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProductionScreen(),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.handyman,
                  label: 'Manual Usage',
                  color: Colors.teal,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ManualUsageScreen(),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.list,
                  label: 'Products List',
                  color: Colors.brown,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductsScreen(businessId: businessId),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.calculate,
                  label: 'Recipe Costs',
                  color: Colors.indigo,
                  onTap: () {
                    _showRecipeListDialog(context);
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.bar_chart,
                  label: 'Reports',
                  color: Colors.deepPurple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReportsScreen(businessId: businessId),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.trending_up,
                  label: 'Profit Analysis',
                  color: Colors.green,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfitAnalysisScreen(businessId: businessId),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.search,
                  label: 'Search',
                  color: Colors.cyan,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SearchScreen(businessId: businessId),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.settings,
                  label: 'Settings',
                  color: Colors.grey,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SettingsScreen(businessId: businessId),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Business Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business Information',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text('Type: ${business.type}'),
                    Text('Created: ${_formatDate(business.createdDate)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Total Inventory Value Card
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Total Inventory Value",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "GHS ${totalInventory.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Low Stock Items
            if (lowStock.isNotEmpty) ...[
              const Text(
                "⚠️ Low Stock Items:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              const SizedBox(height: 10),
              ...lowStock.map((p) {
                final stock = HiveBoxes.getPurchaseBatchBox()
                    .values
                    .where((b) => b.productId == p.id)
                    .fold<double>(0, (prev, b) => prev + b.remainingQuantity);

                return Card(
                  color: Colors.orange.shade50,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(p.name),
                    subtitle: Text('Current stock: ${stock.toStringAsFixed(2)} ${p.unit}'),
                    trailing: Text('Alert at: ${p.lowStockLevel} ${p.unit}'),
                  ),
                );
              }),
              const SizedBox(height: 20),
            ],

            // Production History
            const Text(
              "📊 Recent Production:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...productionHistory.reversed.take(5).map((p) {
              // Safely get recipe
              Recipe? recipe;
              try {
                recipe = HiveBoxes.getRecipeBox()
                    .values
                    .firstWhere((r) => r.id == p.recipeId);
              } catch (e) {
                recipe = null;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.factory, color: Colors.purple),
                  title: Text(recipe?.name ?? 'Unknown Recipe'),
                  subtitle: Text('${p.quantityProduced} units'),
                  trailing: Text(_formatDate(p.date)),
                ),
              );
            }),
            if (productionHistory.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No production records yet'),
                ),
              ),
            const SizedBox(height: 20),

            // Ingredient Usage
            const Text(
              "🥘 Top Ingredients Used:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...ingredientUsage.entries.map((e) {
              // Safely get product
              Product? product;
              try {
                product = HiveBoxes.getProductBox()
                    .values
                    .firstWhere((p) => p.id == e.key);
              } catch (err) {
                product = null;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.shopping_bag, color: Colors.blue),
                  title: Text(product?.name ?? 'Unknown Product'),
                  trailing: Text(
                    '${e.value.toStringAsFixed(2)} ${product?.unit ?? ''}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }),
            if (ingredientUsage.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No ingredient usage recorded yet'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  void _showProductSelectionDialog(BuildContext context) {
    final products = HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == businessId)
        .toList();

    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No products found. Please add a product first.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Product'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                title: Text(product.name),
                subtitle: Text('Unit: ${product.unit}'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddPurchaseScreen(productId: product.id),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showRecipeListDialog(BuildContext context) {
    final recipes = HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == businessId)
        .toList();

    if (recipes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No recipes found. Create a recipe first.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Recipe'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return ListTile(
                title: Text(recipe.name),
                subtitle: Text('Wastage: ${recipe.wastagePercent}%'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecipeDetailsScreen(recipeId: recipe.id),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
      BuildContext context, {
        required IconData icon,
        required String label,
        required Color color,
        required VoidCallback onTap,
      }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color,
                color,
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 36,
                color: Colors.white,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}