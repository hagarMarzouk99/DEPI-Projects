
import '../models/donor_profile_model.dart';

abstract class DonorProfileRepository {
  Future<void> saveProfile(DonorProfileModel profile);
}