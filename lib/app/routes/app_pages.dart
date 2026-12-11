import 'package:get/get.dart';

import '../bindings/auth_binding.dart';
import '../bindings/film_detail_binding.dart';
import '../bindings/film_form_binding.dart';
import '../bindings/home_binding.dart';
import '../middlewares/auth_middleware.dart';
import '../views/auth/login_view.dart';
import '../views/auth/register_view.dart';
import '../views/film/film_detail_view.dart';
import '../views/film/film_form_view.dart';
import '../views/film/film_list_view.dart';
import 'app_routes.dart';

/// Daftar halaman + binding + middleware.
class AppPages {
  AppPages._();

  /// Halaman awal selalu `home`; AuthMiddleware akan mengarahkan ke
  /// login bila belum ada sesi.
  static const String initial = Routes.home;

  static final List<GetPage> pages = [
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
      middlewares: [GuestMiddleware()],
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
      middlewares: [GuestMiddleware()],
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: Routes.home,
      page: () => const FilmListView(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.filmDetail,
      page: () => const FilmDetailView(),
      binding: FilmDetailBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage(
      name: Routes.filmForm,
      page: () => const FilmFormView(),
      binding: FilmFormBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.rightToLeftWithFade,
    ),
  ];
}
