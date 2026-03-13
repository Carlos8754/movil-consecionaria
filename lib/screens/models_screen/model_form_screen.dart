import 'package:flutter/material.dart';
import '../../models/brand.dart';
import '../../models/vehicle_model.dart';
import '../../services/firestore_service.dart';

class ModelFormScreen extends StatefulWidget {
  final VehicleModel? model;
  const ModelFormScreen({super.key, this.model});

  @override
  State<ModelFormScreen> createState() => _ModelFormScreenState();
}

class _ModelFormScreenState extends State<ModelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  String? _selectedBrandId;
  List<Brand> _brands = [];
  bool _loading = false;
  bool _loadingBrands = true;

  bool get _isEditing => widget.model != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _codeCtrl.text = widget.model!.code;
      _nameCtrl.text = widget.model!.name;
      _selectedBrandId = widget.model!.brandId;
    }
    _loadBrands();
  }

  Future<void> _loadBrands() async {
    final brands = await FirestoreService().getBrandsOnce();
    setState(() {
      _brands = brands;
      _loadingBrands = false;
    });
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final service = FirestoreService();
      final model = VehicleModel(
        id: _isEditing
            ? widget.model!.id
            : _codeCtrl.text.trim().toUpperCase(),
        code: _codeCtrl.text.trim().toUpperCase(),
        name: _nameCtrl.text.trim(),
        brandId: _selectedBrandId!,
      );
      _isEditing
          ? await service.updateModel(model)
          : await service.addModel(model);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Modelo' : 'Nuevo Modelo'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _loadingBrands
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _codeCtrl,
                      enabled: !_isEditing,
                      decoration: const InputDecoration(
                        labelText: 'Código *',
                        hintText: 'Ej: CRL',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.code),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo requerido'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre *',
                        hintText: 'Ej: Corolla',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.label),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo requerido'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedBrandId,
                      decoration: const InputDecoration(
                        labelText: 'Marca *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.branding_watermark),
                      ),
                      items: _brands
                          .map((b) => DropdownMenuItem(
                              value: b.id, child: Text(b.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedBrandId = v),
                      validator: (v) =>
                          v == null ? 'Selecciona una marca' : null,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white),
                        onPressed: _loading ? null : _save,
                        icon: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.save),
                        label: Text(_isEditing ? 'Actualizar' : 'Guardar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}