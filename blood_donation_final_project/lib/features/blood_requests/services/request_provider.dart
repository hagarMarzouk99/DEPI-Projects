import 'firestore_request_repository.dart';
import 'request_repository.dart';

RequestRepository get requestRepository =>
    FirestoreRequestRepository.instance;
