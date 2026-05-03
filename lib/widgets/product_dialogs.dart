import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pos/services/pos_provider.dart';
import 'package:pos/widgets/glass_box.dart';

class ProductDialog extends StatefulWidget {
  final Product? product;
  final Function(String name, double price, IconData icon) onSave;

  const ProductDialog({super.key, this.product, required this.onSave});

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  IconData _selectedIcon = LucideIcons.package;

  final List<IconData> _availableIcons = [
    LucideIcons.package,
    LucideIcons.coffee,
    LucideIcons.utensils,
    LucideIcons.cupSoda,
    LucideIcons.zap,
    LucideIcons.cake,
    LucideIcons.apple,
    LucideIcons.iceCream,
    LucideIcons.pizza,
    LucideIcons.beer,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _selectedIcon = widget.product!.icon;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassBox(
        width: 400,
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.product == null ? 'Add New Product' : 'Edit Product',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _textField('Product Name', _nameController, LucideIcons.tag),
            const SizedBox(height: 16),
            _textField('Price (\$)', _priceController, LucideIcons.dollarSign, isNumber: true),
            const SizedBox(height: 24),
            const Text('Select Icon', style: TextStyle(color: Colors.white54, fontSize: 13)),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _availableIcons.length,
                itemBuilder: (context, i) {
                  final icon = _availableIcons[i];
                  final isSelected = icon == _selectedIcon;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIcon = icon),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.cyan.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: isSelected ? Colors.cyan : Colors.transparent),
                      ),
                      child: Icon(icon, color: isSelected ? Colors.cyan : Colors.white54, size: 20),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    final name = _nameController.text;
                    final price = double.tryParse(_priceController.text) ?? 0.0;
                    if (name.isNotEmpty && price > 0) {
                      widget.onSave(name, price, _selectedIcon);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan.withValues(alpha: 0.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.cyan),
                    ),
                  ),
                  child: Text(widget.product == null ? 'Add Product' : 'Save Changes', style: const TextStyle(color: Colors.cyan)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField(String label, TextEditingController controller, IconData icon, {bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 18, color: Colors.cyan),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}
