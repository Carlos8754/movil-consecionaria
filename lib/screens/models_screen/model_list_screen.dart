import 'package:flutter/material.dart';
import '../../models/brand.dart';
import '../../models/vehicle_model.dart';
import '../../services/firestore_service.dart';
import 'model_form_screen.dart';

class ModelListScreen extends StatelessWidget {
  const ModelListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modelos'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const ModelFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Brand>>(
        future: service.getBrandsOnce(),
        builder: (context, brandsSnap) {
          if (!brandsSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final brandMap = {for (var b in brandsSnap.data!) b.id: b};

          return StreamBuilder<List<VehicleModel>>(
            stream: service.getModels(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final models = snapshot.data ?? [];
              if (models.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.car_repair, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No hay modelos registrados',
                          style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: models.length,
                itemBuilder: (context, i) {
                  final m = models[i];
                  final brand = brandMap[m.brandId];
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal,
                        child: Text(m.code.isNotEmpty ? m.code[0] : '?',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                      title: Text(m.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Código: ${m.code}'),
                          Text('Marca: ${brand?.name ?? m.brandId}'),
                        ],
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.teal),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => ModelFormScreen(model: m)),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                _confirmDelete(context, service, m),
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

  void _confirmDelete(
      BuildContext context, FirestoreService service, VehicleModel m) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar modelo'),
        content: Text('¿Eliminar el modelo "${m.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await service.deleteModel(m.id);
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