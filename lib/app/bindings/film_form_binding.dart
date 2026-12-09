import 'package:get/get.dart';

import '../controllers/film_form_controller.dart';
import '../services/film_service.dart';

class FilmFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FilmFormController>(
      () => FilmFormController(Get.find<FilmRepository>()),
    );
  }
}
