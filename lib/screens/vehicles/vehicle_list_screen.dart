import 'package:flutter/material.dart';
import '../../models/brand.dart';
import '../../models/vehicle.dart';
import '../../models/vehicle_model.dart';
import '../../services/firestore_service.dart';
import 'vehicle_form_screen.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehículos'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const VehicleFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait(
            [service.getBrandsOnce(), service.getModelsOnce()]),
        builder: (context, metaSnap) {
          if (!metaSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final brands = metaSnap.data![0] as List<Brand>;
          final models = metaSnap.data![1] as List<VehicleModel>;
          final brandMap = {for (var b in brands) b.id: b};
          final modelMap = {for (var m in models) m.id: m};

          return StreamBuilder<List<Vehicle>>(
            stream: service.getVehicles(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final vehicles = snapshot.data ?? [];
              if (vehicles.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.directions_car,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No hay vehículos registrados',
                          style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: vehicles.length,
                itemBuilder: (context, i) {
                  final v = vehicles[i];
                  final model = modelMap[v.modelId];
                  final brand =
                      model != null ? brandMap[model.brandId] : null;

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(
                        vertical: 5, horizontal: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.directions_car,
                                  color: Colors.deepOrange),
                              const SizedBox(width: 8),
                              Text(v.plate,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const Spacer(),
                              _chip(v.vehicleType, Colors.deepOrange),
                            ],
                          ),
                          const Divider(),
                          _row(Icons.model_training, 'Modelo',
                              model?.name ?? v.modelId),
                          _row(Icons.branding_watermark, 'Marca',
                              brand?.name ?? '–'),
                          _row(Icons.local_gas_station, 'Combustible',
                              v.fuelType),
                          _row(Icons.info_outline, 'Descripción',
                              v.description),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                icon: const Icon(Icons.edit,
                                    size: 18, color: Colors.deepOrange),
                                label: const Text('Editar',
                                    style: TextStyle(
                                        color: Colors.deepOrange)),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          VehicleFormScreen(vehicle: v)),
                                ),
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.delete,
                                    size: 18, color: Colors.red),
                                label: const Text('Eliminar',
                                    style: TextStyle(color: Colors.red)),
                                onPressed: () =>
                                    _confirmDelete(context, service, v),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Text('$label: ',
              style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13)),
          Expanded(
              child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  void _confirmDelete(
      BuildContext context, FirestoreService service, Vehicle v) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar vehículo'),
        content: Text('¿Eliminar el vehículo con placa "${v.plate}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await service.deleteVehicle(v.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Eliminar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}