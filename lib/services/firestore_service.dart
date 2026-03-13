import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/brand.dart';
import '../models/vehicle_model.dart';
import '../models/vehicle.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─────────────── BRANDS ───────────────
  Stream<List<Brand>> getBrands() {
    return _db.collection('brands').snapshots().map((snap) =>
        snap.docs.map((d) => Brand.fromFirestore(d.data(), d.id)).toList());
  }

  Future<List<Brand>> getBrandsOnce() async {
    final snap = await _db.collection('brands').get();
    return snap.docs.map((d) => Brand.fromFirestore(d.data(), d.id)).toList();
  }

  Future<void> addBrand(Brand brand) =>
      _db.collection('brands').doc(brand.code).set(brand.toMap());

  Future<void> updateBrand(Brand brand) =>
      _db.collection('brands').doc(brand.id).update(brand.toMap());

  Future<void> deleteBrand(String id) =>
      _db.collection('brands').doc(id).delete();

  // ─────────────── MODELS ───────────────
  Stream<List<VehicleModel>> getModels() {
    return _db.collection('models').snapshots().map((snap) =>
        snap.docs.map((d) => VehicleModel.fromFirestore(d.data(), d.id)).toList());
  }

  Future<List<VehicleModel>> getModelsOnce() async {
    final snap = await _db.collection('models').get();
    return snap.docs
        .map((d) => VehicleModel.fromFirestore(d.data(), d.id))
        .toList();
  }

  Future<void> addModel(VehicleModel model) =>
      _db.collection('models').doc(model.code).set(model.toMap());

  Future<void> updateModel(VehicleModel model) =>
      _db.collection('models').doc(model.id).update(model.toMap());

  Future<void> deleteModel(String id) =>
      _db.collection('models').doc(id).delete();

  // ─────────────── VEHICLES ───────────────
  Stream<List<Vehicle>> getVehicles() {
    return _db.collection('vehicles').snapshots().map((snap) =>
        snap.docs.map((d) => Vehicle.fromFirestore(d.data(), d.id)).toList());
  }

  Future<void> addVehicle(Vehicle vehicle) =>
      _db.collection('vehicles').doc(vehicle.code).set(vehicle.toMap());

  Future<void> updateVehicle(Vehicle vehicle) =>
      _db.collection('vehicles').doc(vehicle.id).update(vehicle.toMap());

  Future<void> deleteVehicle(String id) =>
      _db.collection('vehicles').doc(id).delete();
}