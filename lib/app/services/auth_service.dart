import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service autentikasi (register, login, logout, cek sesi).
///
/// Hanya folder `services/` yang boleh memanggil `Supabase.instance.client`.
class AuthService extends GetxService {
  SupabaseClient get _client => Supabase.instance.client;

  /// User yang sedang login, `null` bila belum login.
  User? get currentUser => _client.auth.currentUser;

  /// Sesi tersimpan otomatis oleh supabase_flutter, sehingga saat aplikasi
  /// dibuka lagi user langsung dianggap login (auto-login).
  bool get isLoggedIn => _client.auth.currentSession != null;

  String get email => currentUser?.email ?? '';

  /// Stream perubahan status login (signedIn, signedOut, tokenRefreshed, ...).
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  /// Daftar akun baru. Mengembalikan `true` bila langsung mendapat sesi
  /// (konfirmasi email nonaktif), `false` bila harus konfirmasi email dulu.
  Future<bool> register({required String email, required String password}) async {
    final res = await _client.auth.signUp(email: email.trim(), password: password);
    return res.session != null;
  }

  Future<void> login({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }
}
