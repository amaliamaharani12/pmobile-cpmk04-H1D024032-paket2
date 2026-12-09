import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';

/// Middleware untuk halaman yang WAJIB login (home, detail, form).
///
/// Sebelum halaman dibuka, `redirect()` dijalankan lebih dulu. Bila belum
/// ada sesi Supabase, user diarahkan ke halaman login.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthService>();
    if (auth.isLoggedIn) return null; // lanjut ke halaman tujuan
    return const RouteSettings(name: Routes.login);
  }
}

/// Middleware untuk halaman tamu (login, register).
/// Bila sudah login, langsung diarahkan ke home (tidak perlu login ulang).
class GuestMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthService>();
    if (!auth.isLoggedIn) return null;
    return const RouteSettings(name: Routes.home);
  }
}
