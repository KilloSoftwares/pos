import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pos/widgets/glass_box.dart';
import 'package:pos/services/pos_provider.dart';
import 'package:pos/widgets/product_dialogs.dart';
import 'dart:math';

class InventoryView extends ConsumerWidget {
  const InventoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);

    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Inventory', style: Theme.of(context).textTheme.displayLarge),
              ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => ProductDialog(
                      onSave: (name, price, icon) {
                        final newProduct = Product(
                          id: 'PRD-${Random().nextInt(9999)}',
                          name: name,
                          price: price,
                          icon: icon,
                          stock: 100,
                        );
                        ref.read(productsProvider.notifier).addProduct(newProduct);
                      },
                    ),
                  );
                },
                icon: const Icon(LucideIcons.plus, color: Colors.white),
                label: const Text('Add Product', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan.withValues(alpha: 0.2),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: Colors.cyan),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Expanded(
            child: GlassBox(
              padding: EdgeInsets.zero,
              child: SingleChildScrollView(
                child: DataTable(
                  columnSpacing: 20,
                  columns: const [
                    DataColumn(label: Text('Product')),
                    DataColumn(label: Text('Price')),
                    DataColumn(label: Text('Stock')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: products.map((product) {
                    final lowStock = product.stock < 20;
                    return DataRow(cells: [
                      DataCell(Row(
                        children: [
                          Icon(product.icon, size: 20, color: Colors.cyan),
                          const SizedBox(width: 10),
                          Text(product.name),
                        ],
                      )),
                      DataCell(Text('\$${product.price.toStringAsFixed(2)}')),
                      DataCell(Text('${product.stock} units')),
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: lowStock ? Colors.redAccent.withValues(alpha: 0.2) : Colors.greenAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: lowStock ? Colors.redAccent : Colors.greenAccent,
                          ),
                        ),
                        child: Text(
                          lowStock ? 'Low Stock' : 'In Stock',
                          style: TextStyle(
                            color: lowStock ? Colors.redAccent : Colors.greenAccent,
                            fontSize: 12,
                          ),
                        ),
                      )),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(LucideIcons.edit, size: 18, color: Colors.white54),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => ProductDialog(
                                  product: product,
                                  onSave: (name, price, icon) {
                                    final updatedProduct = Product(
                                      id: product.id,
                                      name: name,
                                      price: price,
                                      icon: icon,
                                      stock: product.stock,
                                    );
                                    ref.read(productsProvider.notifier).updateProduct(updatedProduct);
                                  },
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.redAccent),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: Colors.transparent,
                                  content: GlassBox(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(LucideIcons.alertTriangle, color: Colors.redAccent, size: 40),
                                        const SizedBox(height: 20),
                                        const Text('Delete Product?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 10),
                                        Text('Are you sure you want to delete ${product.name}?', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54)),
                                        const SizedBox(height: 30),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          children: [
                                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                            ElevatedButton(
                                              onPressed: () {
                                                ref.read(productsProvider.notifier).deleteProduct(product.id);
                                                Navigator.pop(context);
                                              },
                                              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withValues(alpha: 0.2)),
                                              child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      )),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
