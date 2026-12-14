import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/donor_model.dart';
import 'donor_repository.dart';

class FirestoreDonorRepository implements DonorRepository {
  FirestoreDonorRepository._();
  static final FirestoreDonorRepository instance = FirestoreDonorRepository._();

  final _col = FirebaseFirestore.instance.collection('donors');

  @override
  Future<void> addDonor(DonorModel donor) async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    final fields = donor.toMap()..remove('lastDonationDate');
    if (!donor.sharesLocation) {
      fields['latitude'] = FieldValue.delete();
      fields['longitude'] = FieldValue.delete();
    }
    batch.set(_col.doc(donor.userId), fields, SetOptions(merge: true));
    batch.set(db.collection('users').doc(donor.userId), {
      'area': donor.city,
      'phone': donor.phone,
      'bloodType': donor.bloodType,
      'name': donor.name,
      'isAvailable': donor.isAvailable,
    }, SetOptions(merge: true));
    await batch.commit();
  }

  @override
  Future<List<DonorModel>> getDonors() async {
    final snap = await _col.get();
    return snap.docs.map((d) => DonorModel.fromMap(d.data(), d.id)).toList();
  }

  @override
  Future<List<DonorModel>> searchDonors({
    String? bloodType,
    String? city,
    String? query,
    bool onlyAvailable = true,
  }) async {
    final all = await getDonors();

    return all.where((d) {
      if (onlyAvailable && !d.isAvailable) return false;
      if (bloodType != null && d.bloodType != bloodType) return false;
      if (city != null && d.city.toLowerCase() != city.toLowerCase()) {
        return false;
      }
      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        final hit =
            d.name.toLowerCase().contains(q) ||
            d.city.toLowerCase().contains(q);
        if (!hit) return false;
      }
      return true;
    }).toList();
  }
}
