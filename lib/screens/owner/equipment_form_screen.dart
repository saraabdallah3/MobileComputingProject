import 'package:flutter/material.dart';

import '../../models/category.dart';
import '../../models/equipment.dart';
import '../../services/inventory_service.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';
import '../shared/barcode_scanner_screen.dart';

/// Add or edit one piece of equipment.
class EquipmentFormScreen extends StatefulWidget {
  const EquipmentFormScreen({
    super.key,
    required this.categories,
    this.equipment,
  });

  final List<Category> categories;
  final Equipment? equipment;

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.equipment?.name);
  late final _description = TextEditingController(
    text: widget.equipment?.description,
  );
  late final _barcode = TextEditingController(text: widget.equipment?.barcode);
  late final _imageUrl = TextEditingController(
    text: widget.equipment?.imageUrl,
  );
  late final _price = TextEditingController(
    text: widget.equipment?.pricePerDay.toString(),
  );
  late final _quantity = TextEditingController(
    text: widget.equipment?.totalQuantity.toString(),
  );
  late String? _categoryId =
      widget.categories.any((c) => c.id == widget.equipment?.categoryId)
      ? widget.equipment?.categoryId
      : null;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _barcode,
      _imageUrl,
      _price,
      _quantity,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _scan() async {
    final code = await BarcodeScannerScreen.scan(context);
    if (code != null && mounted) _barcode.text = code;
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await InventoryService().saveEquipment(
        id: widget.equipment?.id,
        name: _name.text.trim(),
        description: _description.text.trim(),
        categoryId: _categoryId!,
        barcode: _barcode.text.trim(),
        imageUrl: _imageUrl.text.trim(),
        pricePerDay: double.parse(_price.text.trim()),
        totalQuantity: int.parse(_quantity.text.trim()),
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, '$error', isError: true);
      }
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    Widget? suffix,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, suffixIcon: suffix),
        validator: validator,
        keyboardType: keyboard,
        maxLines: maxLines,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.equipment == null ? 'Add equipment' : 'Edit equipment',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(_name, 'Name', validator: Validators.required),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final category in widget.categories)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                  ],
                  onChanged: (value) => _categoryId = value,
                  validator: (value) =>
                      value == null ? 'Choose a category' : null,
                ),
              ),
              _field(_description, 'Description', maxLines: 3),
              _field(
                _price,
                'Rental price per day (EGP)',
                validator: Validators.price,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
              ),
              _field(
                _quantity,
                'Total quantity',
                validator: Validators.quantity,
                keyboard: TextInputType.number,
              ),
              _field(
                _barcode,
                'Barcode (optional)',
                suffix: IconButton(
                  tooltip: 'Scan barcode',
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: _scan,
                ),
              ),
              _field(
                _imageUrl,
                'Image URL (optional)',
                keyboard: TextInputType.url,
              ),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Saving...' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
