import '../models/donor_model.dart';

abstract class DonorRepository {
  Future<void> addDonor(DonorModel donor);
  Future<List<DonorModel>> getDonors();
  Future<List<DonorModel>> searchDonors({
    String? bloodType,
    String? city,
    String? query,
    bool onlyAvailable = true,
  });
}

