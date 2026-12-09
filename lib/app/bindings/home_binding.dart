import 'package:get/get.dart';

import '../controllers/film_list_controller.dart';
import '../services/auth_service.dart';
import '../services/film_service.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FilmListController>(
      () => FilmListController(
        Get.find<FilmRepository>(),
        Get.find<AuthService>(),
      ),
    );
  }
}
