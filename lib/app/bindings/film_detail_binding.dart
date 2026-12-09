import 'package:get/get.dart';

import '../controllers/film_detail_controller.dart';
import '../services/film_service.dart';

class FilmDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FilmDetailController>(
      () => FilmDetailController(Get.find<FilmRepository>()),
    );
  }
}
