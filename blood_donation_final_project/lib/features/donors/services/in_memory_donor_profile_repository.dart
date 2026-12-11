// in_memory_donor_profile_repository.dart
import '../models/donor_profile_model.dart';
import 'donor_profile_repository.dart';

class InMemoryDonorProfileRepository implements DonorProfileRepository {
  DonorProfileModel? _saved;

  @override
  Future<void> saveProfile(DonorProfileModel profile) async {
    await Future.delayed(const Duration(milliseconds: 600)); 
    _saved = profile;
  }
}