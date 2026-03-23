import 'package:flutter/material.dart';
import '../database/hive_boxes.dart';
import '../models/product.dart';
import '../models/recipe.dart';
import '../models/production.dart';
import 'recipe_details_screen.dart';
import 'add_purchase_screen.dart';
import 'package:intl/intl.dart';

class SearchScreen extends StatefulWidget {
  final String businessId;
  const SearchScreen({super.key, required this.businessId});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final searchController = TextEditingController();
  String searchQuery = '';
  String selectedFilter = 'All';
  final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

  final List<String> filters = ['All', 'Products', 'Recipes', 'Production'];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Container(
            padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Search Field
                Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Search products, recipes...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            searchQuery = '';
                          });
                        },
                      )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase().trim();
                      });
                    },
                  ),
                ),
                const SizedBox(height: 8),
                // Filter Chips
                SizedBox(
                  height: 35,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: filters.length,
                    itemBuilder: (context, index) {
                      final filter = filters[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            filter,
                            style: TextStyle(
                              fontSize: 12,
                              color: selectedFilter == filter ? Colors.white : Colors.black87,
                            ),
                          ),
                          selected: selectedFilter == filter,
                          onSelected: (selected) {
                            setState(() {
                              selectedFilter = filter;
                            });
                          },
                          backgroundColor: Colors.white,
                          selectedColor: Colors.blue,
                          checkmarkColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _buildSearchResults(),
    );
  }

  Widget _buildSearchResults() {
    if (searchQuery.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Start typing to search',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    List<Widget> results = [];

    // Search Products
    if (selectedFilter == 'All' || selectedFilter == 'Products') {
      final products = HiveBoxes.getProductBox()
          .values
          .where((p) =>
      p.businessId == widget.businessId &&
          p.name.toLowerCase().contains(searchQuery))
          .toList();

      if (products.isNotEmpty) {
        results.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Products (${products.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        );
        results.addAll(products.map((p) => _buildProductCard(p)));
      }
    }

    // Search Recipes
    if (selectedFilter == 'All' || selectedFilter == 'Recipes') {
      final recipes = HiveBoxes.getRecipeBox()
          .values
          .where((r) =>
      r.businessId == widget.businessId &&
          r.name.toLowerCase().contains(searchQuery))
          .toList();

      if (recipes.isNotEmpty) {
        results.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Recipes (${recipes.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        );
        results.addAll(recipes.map((r) => _buildRecipeCard(r)));
      }
    }

    // Search Production
    if (selectedFilter == 'All' || selectedFilter == 'Production') {
      final productions = HiveBoxes.getProductionBox()
          .values
          .where((p) {
        final recipe = HiveBoxes.getRecipeBox().get(p.recipeId);
        return recipe?.businessId == widget.businessId &&
            (recipe?.name.toLowerCase().contains(searchQuery) ?? false);
      })
          .toList();

      if (productions.isNotEmpty) {
        results.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Production (${productions.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        );
        results.addAll(productions.map((p) => _buildProductionCard(p)));
      }
    }

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No results found for "$searchQuery"',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: results,
    );
  }

  Widget _buildProductCard(Product product) {
    final stock = HiveBoxes.getPurchaseBatchBox()
        .values
        .where((b) => b.productId == product.id)
        .fold<double>(0, (prev, b) => prev + b.remainingQuantity);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: stock <= product.lowStockLevel ? Colors.orange : Colors.blue,
          child: Text(
            product.name.isNotEmpty ? product.name[0].toUpperCase() : '?',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Stock: ${stock.toStringAsFixed(1)} ${product.unit}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.add_shopping_cart, color: Colors.green, size: 20),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddPurchaseScreen(productId: product.id),
              ),
            ).then((_) => setState(() {}));
          },
          tooltip: 'Record Purchase',
        ),
      ),
    );
  }

  Widget _buildRecipeCard(Recipe recipe) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: Colors.purple,
          child: const Icon(Icons.restaurant_menu, color: Colors.white, size: 16),
        ),
        title: Text(
          recipe.name,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Wastage: ${recipe.wastagePercent}%',
          style: const TextStyle(fontSize: 12),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RecipeDetailsScreen(recipeId: recipe.id),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductionCard(Production production) {
    final recipe = HiveBoxes.getRecipeBox().get(production.recipeId);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: Colors.orange,
          child: const Icon(Icons.factory, color: Colors.white, size: 16),
        ),
        title: Text(
          recipe?.name ?? 'Unknown Recipe',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${production.quantityProduced} units • ${dateFormat.format(production.date)}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Text(
          'GHS ${production.totalCost.toStringAsFixed(0)}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }
}