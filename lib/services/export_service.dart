// services/export_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../database/hive_boxes.dart';
import '../models/production.dart';
import 'settings_service.dart';

class ExportService {
  final NumberFormat currencyFormat = NumberFormat.currency(locale: 'en_US', symbol: '');
  final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
  final DateFormat fileDateFormat = DateFormat('yyyyMMdd_HHmmss');

  // Cache for fonts
  static pw.Font? _regularFont;
  static pw.Font? _boldFont;

  // Load fonts (call this before generating PDF)
  Future<void> _loadFonts() async {
    if (_regularFont != null && _boldFont != null) return;

    try {
      // Load default fonts from package
      _regularFont = pw.Font.helvetica();
      _boldFont = pw.Font.helveticaBold();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading fonts: $e');
      }
      // Fallback to built-in fonts
      _regularFont = pw.Font.courier();
      _boldFont = pw.Font.courierBold();
    }
  }

  // Export as CSV and share
  Future<void> exportAsCSV(String businessId) async {
    final business = HiveBoxes.getBusinessBox().get(businessId);
    if (business == null) throw Exception('Business not found');

    final currency = await SettingsService.getDefaultCurrency();
    final StringBuffer csv = StringBuffer();

    // Business Info Header
    csv.writeln('COSTCRAFT REPORT');
    csv.writeln('Business: ${business.name}');
    csv.writeln('Type: ${business.type}');
    csv.writeln('Date: ${dateFormat.format(DateTime.now())}');
    csv.writeln('Currency: $currency');
    csv.writeln();

    // === INVENTORY SUMMARY ===
    csv.writeln('INVENTORY SUMMARY');
    csv.writeln('Product,Unit,Current Stock,Low Stock Level,Status,Value ($currency)');

    final products = HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == businessId)
        .toList();

    double totalInventoryValue = 0;

    for (var product in products) {
      final stock = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((b) => b.productId == product.id)
          .fold<double>(0, (prev, b) => prev + b.remainingQuantity);

      final value = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((b) => b.productId == product.id)
          .fold<double>(0, (prev, b) => prev + (b.remainingQuantity * b.unitCost));

      totalInventoryValue += value;

      final status = stock <= product.lowStockLevel ? 'LOW STOCK' : 'OK';

      csv.writeln('"${product.name}",${product.unit},${stock.toStringAsFixed(2)},${product.lowStockLevel},$status,${value.toStringAsFixed(2)}');
    }

    csv.writeln(',,,,,Total,${totalInventoryValue.toStringAsFixed(2)}');
    csv.writeln();

    // === PURCHASE HISTORY ===
    csv.writeln('PURCHASE HISTORY');
    csv.writeln('Product,Date,Quantity,Unit Cost ($currency),Total Cost ($currency),Remaining');

    for (var product in products) {
      final purchases = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((p) => p.productId == product.id)
          .toList()
        ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));

      for (var purchase in purchases) {
        csv.writeln('"${product.name}",${dateFormat.format(purchase.purchaseDate)},${purchase.quantityBought},${purchase.unitCost.toStringAsFixed(2)},${purchase.totalCost.toStringAsFixed(2)},${purchase.remainingQuantity}');
      }
    }
    csv.writeln();

    // === RECIPES ===
    csv.writeln('RECIPES');
    csv.writeln('Recipe,Wastage %,Ingredient,Quantity Required,Unit,Estimated Cost ($currency)');

    final recipes = HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == businessId)
        .toList();

    for (var recipe in recipes) {
      final ingredients = HiveBoxes.getRecipeIngredientBox()
          .values
          .where((i) => i.recipeId == recipe.id)
          .toList();

      if (ingredients.isEmpty) {
        csv.writeln('"${recipe.name}",${recipe.wastagePercent}%,No ingredients,,,,');
      } else {
        double recipeCost = 0;
        for (var ingredient in ingredients) {
          final product = HiveBoxes.getProductBox().get(ingredient.productId);

          // Calculate ingredient cost based on FIFO
          double ingredientCost = 0;
          final batches = HiveBoxes.getPurchaseBatchBox()
              .values
              .where((b) => b.productId == ingredient.productId && b.remainingQuantity > 0)
              .toList()
            ..sort((a, b) => a.purchaseDate.compareTo(b.purchaseDate));

          double needed = ingredient.quantityRequired;
          for (var batch in batches) {
            if (needed <= 0) break;
            double fromBatch = needed <= batch.remainingQuantity ? needed : batch.remainingQuantity;
            ingredientCost += fromBatch * batch.unitCost;
            needed -= fromBatch;
          }

          recipeCost += ingredientCost;
          csv.writeln('"${recipe.name}",${recipe.wastagePercent}%,"${product?.name ?? 'Unknown'}",${ingredient.quantityRequired},${ingredient.unit},${ingredientCost.toStringAsFixed(2)}');
        }
        // Add wastage
        recipeCost += recipeCost * (recipe.wastagePercent / 100);
        csv.writeln('"${recipe.name}",,,,Subtotal,${recipeCost.toStringAsFixed(2)}');
      }
    }
    csv.writeln();

    // === PRODUCTION HISTORY ===
    csv.writeln('PRODUCTION HISTORY');
    csv.writeln('Recipe,Date,Quantity,Total Cost ($currency),Cost Per Unit ($currency)');

    for (var recipe in recipes) {
      final productions = HiveBoxes.getProductionBox()
          .values
          .where((p) => p.recipeId == recipe.id)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

      for (var production in productions) {
        final costPerUnit = production.totalCost / production.quantityProduced;
        csv.writeln('"${recipe.name}",${dateFormat.format(production.date)},${production.quantityProduced},${production.totalCost.toStringAsFixed(2)},${costPerUnit.toStringAsFixed(2)}');
      }
    }
    csv.writeln();

    // === MANUAL USAGE ===
    csv.writeln('MANUAL USAGE');
    csv.writeln('Product,Date,Quantity Used,Unit,Reason');

    for (var product in products) {
      final usages = HiveBoxes.getManualUsageBox()
          .values
          .where((u) => u.productId == product.id)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

      for (var usage in usages) {
        csv.writeln('"${product.name}",${dateFormat.format(usage.date)},${usage.quantityUsed},${product.unit},"${usage.reason}"');
      }
    }

    // Save to file
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'CostCraft_Report_${business.name}_${fileDateFormat.format(DateTime.now())}.csv';
    final file = File('${directory.path}/$fileName');

    await file.writeAsString(csv.toString());

    // Share the file
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'CostCraft Report - ${business.name}',
    );
  }

  // Export as PDF
  Future<void> exportAsPDF(String businessId) async {
    try {
      final business = HiveBoxes.getBusinessBox().get(businessId);
      if (business == null) throw Exception('Business not found');

      final currency = await SettingsService.getDefaultCurrency();

      // Load fonts first
      await _loadFonts();

      // Create PDF document
      final pdf = pw.Document(
        title: 'CostCraft Report - ${business.name}',
        author: 'CostCraft',
        subject: 'Production Cost Report',
        keywords: 'cost, production, inventory, report',
      );

      // Get data
      final products = HiveBoxes.getProductBox()
          .values
          .where((p) => p.businessId == businessId)
          .toList();

      final recipes = HiveBoxes.getRecipeBox()
          .values
          .where((r) => r.businessId == businessId)
          .toList();

      // Calculate totals
      double totalInventoryValue = 0;
      for (var product in products) {
        final value = HiveBoxes.getPurchaseBatchBox()
            .values
            .where((b) => b.productId == product.id)
            .fold<double>(0, (prev, b) => prev + (b.remainingQuantity * b.unitCost));
        totalInventoryValue += value;
      }

      // Add cover page
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text(
                    'CostCraft',
                    style: pw.TextStyle(
                      font: _boldFont,
                      fontSize: 40,
                      color: PdfColors.blue,
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    'Production Cost Report',
                    style: pw.TextStyle(
                      font: _regularFont,
                      fontSize: 24,
                    ),
                  ),
                  pw.SizedBox(height: 40),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(20),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Text(
                          'Business: ${business.name}',
                          style: pw.TextStyle(font: _regularFont),
                        ),
                        pw.Text(
                          'Type: ${business.type}',
                          style: pw.TextStyle(font: _regularFont),
                        ),
                        pw.Text(
                          'Date: ${dateFormat.format(DateTime.now())}',
                          style: pw.TextStyle(font: _regularFont),
                        ),
                        pw.Text(
                          'Currency: $currency',
                          style: pw.TextStyle(font: _regularFont),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      // Inventory Summary Page
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Inventory Summary',
                  style: pw.TextStyle(
                    font: _boldFont,
                    fontSize: 24,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue50,
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Total Inventory Value:',
                        style: pw.TextStyle(
                          font: _boldFont,
                        ),
                      ),
                      pw.Text(
                        '$currency ${totalInventoryValue.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                          font: _boldFont,
                          color: PdfColors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey),
                  children: [
                    pw.TableRow(
                      decoration: pw.BoxDecoration(color: PdfColors.grey300),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Product',
                            style: pw.TextStyle(font: _boldFont),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Stock',
                            style: pw.TextStyle(font: _boldFont),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Status',
                            style: pw.TextStyle(font: _boldFont),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Value ($currency)',
                            style: pw.TextStyle(font: _boldFont),
                          ),
                        ),
                      ],
                    ),
                    ...products.map((product) {
                      final stock = HiveBoxes.getPurchaseBatchBox()
                          .values
                          .where((b) => b.productId == product.id)
                          .fold<double>(0, (prev, b) => prev + b.remainingQuantity);

                      final value = HiveBoxes.getPurchaseBatchBox()
                          .values
                          .where((b) => b.productId == product.id)
                          .fold<double>(0, (prev, b) => prev + (b.remainingQuantity * b.unitCost));

                      final isLowStock = stock <= product.lowStockLevel;

                      return pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              product.name,
                              style: pw.TextStyle(font: _regularFont),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              '${stock.toStringAsFixed(2)} ${product.unit}',
                              style: pw.TextStyle(font: _regularFont),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              isLowStock ? 'LOW STOCK' : 'OK',
                              style: pw.TextStyle(
                                font: _boldFont,
                                color: isLowStock ? PdfColors.red : PdfColors.green,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              value.toStringAsFixed(2),
                              style: pw.TextStyle(font: _regularFont),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ],
            );
          },
        ),
      );

      // Recipes Page
      if (recipes.isNotEmpty) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Recipes',
                    style: pw.TextStyle(
                      font: _boldFont,
                      fontSize: 24,
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  ...recipes.map((recipe) {
                    final ingredients = HiveBoxes.getRecipeIngredientBox()
                        .values
                        .where((i) => i.recipeId == recipe.id)
                        .toList();

                    return pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 20),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            recipe.name,
                            style: pw.TextStyle(
                              font: _boldFont,
                              fontSize: 18,
                            ),
                          ),
                          pw.Text(
                            'Wastage: ${recipe.wastagePercent}%',
                            style: pw.TextStyle(font: _regularFont),
                          ),
                          pw.SizedBox(height: 10),
                          if (ingredients.isEmpty)
                            pw.Text(
                              'No ingredients added',
                              style: pw.TextStyle(font: _regularFont),
                            )
                          else
                            pw.Table(
                              border: pw.TableBorder.all(color: PdfColors.grey),
                              children: [
                                pw.TableRow(
                                  decoration: pw.BoxDecoration(color: PdfColors.grey300),
                                  children: [
                                    pw.Padding(
                                      padding: const pw.EdgeInsets.all(5),
                                      child: pw.Text(
                                        'Ingredient',
                                        style: pw.TextStyle(font: _boldFont),
                                      ),
                                    ),
                                    pw.Padding(
                                      padding: const pw.EdgeInsets.all(5),
                                      child: pw.Text(
                                        'Quantity',
                                        style: pw.TextStyle(font: _boldFont),
                                      ),
                                    ),
                                    pw.Padding(
                                      padding: const pw.EdgeInsets.all(5),
                                      child: pw.Text(
                                        'Unit',
                                        style: pw.TextStyle(font: _boldFont),
                                      ),
                                    ),
                                  ],
                                ),
                                ...ingredients.map((ingredient) {
                                  final product = HiveBoxes.getProductBox().get(ingredient.productId);
                                  return pw.TableRow(
                                    children: [
                                      pw.Padding(
                                        padding: const pw.EdgeInsets.all(5),
                                        child: pw.Text(
                                          product?.name ?? 'Unknown',
                                          style: pw.TextStyle(font: _regularFont),
                                        ),
                                      ),
                                      pw.Padding(
                                        padding: const pw.EdgeInsets.all(5),
                                        child: pw.Text(
                                          ingredient.quantityRequired.toString(),
                                          style: pw.TextStyle(font: _regularFont),
                                        ),
                                      ),
                                      pw.Padding(
                                        padding: const pw.EdgeInsets.all(5),
                                        child: pw.Text(
                                          ingredient.unit,
                                          style: pw.TextStyle(font: _regularFont),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        );
      }

      // Production History Page
      final allProductions = <Production>[];
      for (var recipe in recipes) {
        allProductions.addAll(
            HiveBoxes.getProductionBox()
                .values
                .where((p) => p.recipeId == recipe.id)
                .toList()
        );
      }

      if (allProductions.isNotEmpty) {
        allProductions.sort((a, b) => b.date.compareTo(a.date));

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Production History',
                    style: pw.TextStyle(
                      font: _boldFont,
                      fontSize: 24,
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.grey),
                    children: [
                      pw.TableRow(
                        decoration: pw.BoxDecoration(color: PdfColors.grey300),
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              'Date',
                              style: pw.TextStyle(font: _boldFont),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              'Recipe',
                              style: pw.TextStyle(font: _boldFont),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              'Quantity',
                              style: pw.TextStyle(font: _boldFont),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              'Total Cost ($currency)',
                              style: pw.TextStyle(font: _boldFont),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              'Cost/Unit',
                              style: pw.TextStyle(font: _boldFont),
                            ),
                          ),
                        ],
                      ),
                      ...allProductions.take(50).map((production) {
                        final recipe = HiveBoxes.getRecipeBox().get(production.recipeId);
                        final costPerUnit = production.totalCost / production.quantityProduced;
                        return pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text(
                                dateFormat.format(production.date),
                                style: pw.TextStyle(font: _regularFont),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text(
                                recipe?.name ?? 'Unknown',
                                style: pw.TextStyle(font: _regularFont),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text(
                                production.quantityProduced.toString(),
                                style: pw.TextStyle(font: _regularFont),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text(
                                production.totalCost.toStringAsFixed(2),
                                style: pw.TextStyle(font: _regularFont),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text(
                                costPerUnit.toStringAsFixed(2),
                                style: pw.TextStyle(font: _regularFont),
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                  if (allProductions.length > 50)
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'Showing last 50 of ${allProductions.length} records',
                        style: pw.TextStyle(
                          font: _regularFont,
                          color: PdfColors.grey,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      }

      // Save PDF
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'CostCraft_Report_${business.name}_${fileDateFormat.format(DateTime.now())}.pdf';
      final file = File('${directory.path}/$fileName');

      // Write PDF to file
      final pdfData = await pdf.save();
      await file.writeAsBytes(pdfData);

      // Verify file was created
      if (!await file.exists()) {
        throw Exception('PDF file was not created');
      }

      // Share the file
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'CostCraft PDF Report - ${business.name}',
      );

    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('PDF Export Error: $e');
      }
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Export as JSON backup
  Future<void> exportAsJson(String businessId) async {
    final business = HiveBoxes.getBusinessBox().get(businessId);
    if (business == null) throw Exception('Business not found');

    final Map<String, dynamic> exportData = {
      'business': {
        'id': business.id,
        'name': business.name,
        'type': business.type,
        'createdDate': business.createdDate.toIso8601String(),
      },
      'products': [],
      'purchases': [],
      'recipes': [],
      'recipeIngredients': [],
      'productions': [],
      'manualUsages': [],
      'exportDate': DateTime.now().toIso8601String(),
      'version': '1.0.0',
    };

    // Export products
    final products = HiveBoxes.getProductBox()
        .values
        .where((p) => p.businessId == businessId)
        .toList();

    for (var product in products) {
      exportData['products'].add({
        'id': product.id,
        'name': product.name,
        'unit': product.unit,
        'lowStockLevel': product.lowStockLevel,
      });
    }

    // Export purchases
    for (var product in products) {
      final purchases = HiveBoxes.getPurchaseBatchBox()
          .values
          .where((p) => p.productId == product.id)
          .toList();

      for (var purchase in purchases) {
        exportData['purchases'].add({
          'id': purchase.id,
          'productId': purchase.productId,
          'quantityBought': purchase.quantityBought,
          'remainingQuantity': purchase.remainingQuantity,
          'totalCost': purchase.totalCost,
          'unitCost': purchase.unitCost,
          'purchaseDate': purchase.purchaseDate.toIso8601String(),
        });
      }
    }

    // Export recipes
    final recipes = HiveBoxes.getRecipeBox()
        .values
        .where((r) => r.businessId == businessId)
        .toList();

    for (var recipe in recipes) {
      exportData['recipes'].add({
        'id': recipe.id,
        'name': recipe.name,
        'wastagePercent': recipe.wastagePercent,
      });

      // Export recipe ingredients
      final ingredients = HiveBoxes.getRecipeIngredientBox()
          .values
          .where((i) => i.recipeId == recipe.id)
          .toList();

      for (var ingredient in ingredients) {
        exportData['recipeIngredients'].add({
          'recipeId': ingredient.recipeId,
          'productId': ingredient.productId,
          'quantityRequired': ingredient.quantityRequired,
          'unit': ingredient.unit,
        });
      }
    }

    // Export productions
    for (var recipe in recipes) {
      final productions = HiveBoxes.getProductionBox()
          .values
          .where((p) => p.recipeId == recipe.id)
          .toList();

      for (var production in productions) {
        exportData['productions'].add({
          'id': production.id,
          'recipeId': production.recipeId,
          'quantityProduced': production.quantityProduced,
          'date': production.date.toIso8601String(),
          'totalCost': production.totalCost,
        });
      }
    }

    // Export manual usages
    for (var product in products) {
      final usages = HiveBoxes.getManualUsageBox()
          .values
          .where((u) => u.productId == product.id)
          .toList();

      for (var usage in usages) {
        exportData['manualUsages'].add({
          'productId': usage.productId,
          'quantityUsed': usage.quantityUsed,
          'reason': usage.reason,
          'date': usage.date.toIso8601String(),
        });
      }
    }

    // Save to file
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'CostCraft_Backup_${business.name}_${fileDateFormat.format(DateTime.now())}.json';
    final file = File('${directory.path}/$fileName');

    await file.writeAsString(jsonEncode(exportData));

    // Share the file
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'CostCraft Backup - ${business.name}',
    );
  }
}