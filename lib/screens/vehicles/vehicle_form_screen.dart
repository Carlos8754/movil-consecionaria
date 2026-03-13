import 'package:flutter/material.dart';
import '../../models/vehicle.dart';
import '../../models/vehicle_model.dart';
import '../../services/firestore_service.dart';

const List<String> kFuelTypes = ['Gasolina', 'Diesel'];
const List<String> kVehicleTypes = [
  'Turismo',
  'SUV',
  'Pick Up',
  'Hatchback',
  'Camioneta'
];

class VehicleFormScreen extends StatefulWidget {
  final Vehicle? vehicle;
  const VehicleFormScreen({super.key, this.vehicle});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String? _selectedModelId;
  String? _selectedFuelType;
  String? _selectedVehicleType;
  List<VehicleModel> _models = [];
  bool _loading = false;
  bool _loadingModels = true;

  bool get _isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final v = widget.vehicle!;
      _codeCtrl.text = v.code;
      _plateCtrl.text = v.plate;
      _descCtrl.text = v.description;
      _selectedModelId = v.modelId;
      _selectedFuelType = v.fuelType;
      _selectedVehicleType = v.vehicleType;
    }
    _loadModels();
  }

  Future<void> _loadModels() async {
    final models = await FirestoreService().getModelsOnce();
    setState(() {
      _models = models;
      _loadingModels = false;
    });
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _plateCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final service = FirestoreService();
      final vehicle = Vehicle(
        id: _isEditing
            ? widget.vehicle!.id
            : _codeCtrl.text.trim().toUpperCase(),
        code: _codeCtrl.text.trim().toUpperCase(),
        plate: _plateCtrl.text.trim().toUpperCase(),
        modelId: _selectedModelId!,
        description: _descCtrl.text.trim(),
        fuelType: _selectedFuelType!,
        vehicleType: _selectedVehicleType!,
      );
      _isEditing
          ? await service.updateVehicle(vehicle)
          : await service.addVehicle(vehicle);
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
        title: Text(_isEditing ? 'Editar Vehículo' : 'Nuevo Vehículo'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: _loadingModels
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                        hintText: 'Ej: V001',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.tag),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo requerido'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _plateCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Placa *',
                        hintText: 'Ej: HAA-1234',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.credit_card),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo requerido'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedModelId,
                      decoration: const InputDecoration(
                        labelText: 'Modelo *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.model_training),
                      ),
                      items: _models
                          .map((m) => DropdownMenuItem(
                              value: m.id, child: Text(m.name)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedModelId = v),
                      validator: (v) =>
                          v == null ? 'Selecciona un modelo' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedFuelType,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de Combustible *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.local_gas_station),
                      ),
                      items: kFuelTypes
                          .map((f) => DropdownMenuItem(
                              value: f, child: Text(f)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedFuelType = v),
                      validator: (v) =>
                          v == null ? 'Selecciona el combustible' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedVehicleType,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de Vehículo *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.directions_car),
                      ),
                      items: kVehicleTypes
                          .map((t) => DropdownMenuItem(
                              value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedVehicleType = v),
                      validator: (v) =>
                          v == null ? 'Selecciona el tipo' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Descripción *',
                        hintText: 'Ej: Vehículo sedán en buen estado',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo requerido'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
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