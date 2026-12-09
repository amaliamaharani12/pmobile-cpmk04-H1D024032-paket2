import 'package:get/get.dart';

import '../services/auth_service.dart';
import '../services/film_service.dart';
import '../services/storage_service.dart';

/// Binding awal: service dibuat sekali dan hidup selama aplikasi berjalan.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthService>(AuthService(), permanent: true);
    Get.put<StorageService>(StorageService(), permanent: true);
    Get.put<FilmRepository>(
      FilmService(Get.find<StorageService>()),
      permanent: true,
    );
  }
}
