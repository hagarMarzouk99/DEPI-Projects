import '../models/donor_model.dart';
import 'donor_repository.dart';

class InMemoryDonorRepository implements DonorRepository {
  InMemoryDonorRepository._() {
    _seed();
  }
  static final InMemoryDonorRepository instance = InMemoryDonorRepository._();

  
  factory InMemoryDonorRepository() => instance;

  final List<DonorModel> _donors = [];

  void _seed() {
    DonorModel d(String id, String name, String bt, String city, double lat,
            double lng, {bool available = true, String phone = '+201000000000'}) =>
        DonorModel(
          id: id,
          userId: 'user_$id',
          name: name,
          bloodType: bt,
          phone: phone,
          city: city,
          latitude: lat,
          longitude: lng,
          isAvailable: available,
          createdAt: DateTime.now(),
        );

    _donors.addAll([
      d('d1', 'Elena Rostova', 'O-', 'Maadi', 29.9602, 31.2569,
          phone: '+201001110001'),
      d('d2', 'Marcus Chen', 'O+', 'Zamalek', 30.0609, 31.2197,
          phone: '+201001110002'),
      d('d3', 'Priya Patel', 'O-', 'Nasr City', 30.0511, 31.3656,
          available: false, phone: '+201001110003'),
      d('d4', 'Omar Hassan', 'A+', 'Heliopolis', 30.0911, 31.3225,
          phone: '+201001110004'),
      d('d5', 'Sara Ali', 'B+', 'Giza', 30.0131, 31.2089,
          phone: '+201001110005'),
      d('d6', 'Mahmoud Adel', 'AB+', 'Zagazig', 30.5877, 31.5020,
          phone: '+201001110006'),
    ]);
  }

  @override
  Future<void> addDonor(DonorModel donor) async {
    await Future.delayed(const Duration(milliseconds: 200));
    
    _donors.removeWhere((x) => x.userId == donor.userId);
    _donors.add(donor);
  }

  @override
  Future<List<DonorModel>> getDonors() async => List.unmodifiable(_donors);

  @override
  Future<List<DonorModel>> searchDonors({
    String? bloodType,
    String? city,
    String? query,
    bool onlyAvailable = true,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    return _donors.where((d) {
      if (onlyAvailable && !d.isAvailable) return false;
      if (bloodType != null && d.bloodType != bloodType) return false;
      if (city != null && d.city.toLowerCase() != city.toLowerCase()) {
        return false;
      }
      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        final hit = d.name.toLowerCase().contains(q) ||
            d.city.toLowerCase().contains(q);
        if (!hit) return false;
      }
      return true;
    }).toList();
  }
}