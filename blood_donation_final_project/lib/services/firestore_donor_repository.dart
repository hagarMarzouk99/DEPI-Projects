import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drop1/features/donors/models/donor_model.dart';
import 'package:drop1/features/donors/services/donor_repository.dart';


class FirestoreDonorRepository implements DonorRepository {
  final CollectionReference<Map<String, dynamic>> _col = FirebaseFirestore
      .instance
      .collection('donors');

  @override
  Future<void> addDonor(DonorModel donor) async {
    await _col.doc(donor.id).set(donor.toMap());
  }

  @override
  Future<List<DonorModel>> getDonors() async {
    final snap = await _col.get();
    return snap.docs.map((d) => DonorModel.fromMap(d.data(), d.id)).toList();
  }

  @override
  @override
  Future<List<DonorModel>> searchDonors({
    String? bloodType,
    String? city,
    bool onlyAvailable = true,
    String? query,
  }) async {
    Query<Map<String, dynamic>> q = _col;
    if (onlyAvailable) q = q.where('isAvailable', isEqualTo: true);
    if (bloodType != null && bloodType.isNotEmpty) {
      q = q.where('bloodType', isEqualTo: bloodType);
    }
    if (city != null && city.isNotEmpty) {
      q = q.where('city', isEqualTo: city);
    }
    final snap = await q.get();
    var donors = snap.docs
        .map((d) => DonorModel.fromMap(d.data(), d.id))
        .toList();

    if (query != null && query.trim().isNotEmpty) {
      final s = query.trim().toLowerCase();
      donors = donors
          .where(
            (d) =>
                d.name.toLowerCase().contains(s) ||
                d.city.toLowerCase().contains(s),
          )
          .toList();
    }
    return donors;
  }
}
