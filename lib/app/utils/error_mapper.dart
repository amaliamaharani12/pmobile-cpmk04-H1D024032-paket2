import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Menerjemahkan exception dari Supabase / jaringan menjadi pesan
/// berbahasa Indonesia yang ramah untuk ditampilkan di UI.
class ErrorMapper {
  ErrorMapper._();

  static const String noInternet =
      'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.';

  static String message(Object error) {
    if (_isNetworkError(error)) return noInternet;
    if (error is PostgrestException) return _postgrest(error);
    if (error is AuthException) return _auth(error);
    if (error is StorageException) return _storage(error);
    if (error is TimeoutException) {
      return 'Permintaan terlalu lama. Coba lagi beberapa saat.';
    }
    return 'Terjadi kesalahan tak terduga. Silakan coba lagi.';
  }

  static bool _isNetworkError(Object error) {
    if (error is http.ClientException) return true;
    if (error is AuthRetryableFetchException) return true;
    final text = error.toString();
    return text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('Connection refused') ||
        text.contains('Connection reset') ||
        text.contains('Network is unreachable') ||
        text.contains('XMLHttpRequest error') ||
        text.contains('Failed to fetch') ||
        text.contains('ClientException');
  }

  static String _postgrest(PostgrestException e) {
    switch (e.code) {
      case '23505': // unique_violation
        return 'Film sudah ada di koleksi.';
      case '23514': // check_violation
        return 'Data tidak memenuhi aturan. Periksa kembali isian form.';
      case '23502': // not_null_violation
        return 'Ada kolom wajib yang belum diisi.';
      case '23503': // foreign_key_violation
        return 'Data terkait tidak ditemukan.';
      case '22P02': // invalid_text_representation
      case '22003': // numeric_value_out_of_range
        return 'Format data tidak valid.';
      case '42501': // insufficient_privilege (RLS)
        return 'Akses ditolak. Kamu hanya bisa mengubah data milikmu sendiri.';
      case 'PGRST116': // .single() tapi 0 baris
        return 'Data film tidak ditemukan atau bukan milikmu.';
      case 'PGRST301':
      case 'PGRST303':
        return 'Sesi login sudah berakhir. Silakan login ulang.';
      case '42P01':
      case 'PGRST205':
        return 'Tabel belum dibuat. Jalankan supabase/schema.sql dulu.';
    }
    return 'Gagal memproses data (${e.code ?? 'tanpa kode'}).';
  }

  static String _auth(AuthException e) {
    final msg = e.message.toLowerCase();
    final code = e.code ?? '';
    if (code == 'invalid_credentials' ||
        msg.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        msg.contains('already registered')) {
      return 'Email sudah terdaftar. Silakan login.';
    }
    if (code == 'email_not_confirmed' || msg.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Cek kotak masuk email kamu.';
    }
    if (e is AuthWeakPasswordException ||
        code == 'weak_password' ||
        msg.contains('password should be')) {
      return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
    }
    if (code == 'over_email_send_rate_limit' ||
        code == 'over_request_rate_limit' ||
        e.statusCode == '429') {
      return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
    }
    if (code == 'email_address_invalid' || msg.contains('invalid format')) {
      return 'Format email tidak valid.';
    }
    if (code == 'signup_disabled') {
      return 'Pendaftaran akun sedang dinonaktifkan.';
    }
    if (e is AuthSessionMissingException) {
      return 'Sesi login tidak ditemukan. Silakan login ulang.';
    }
    return 'Autentikasi gagal. Silakan coba lagi.';
  }

  static String _storage(StorageException e) {
    final msg = e.message.toLowerCase();
    switch (e.statusCode) {
      case '413':
        return 'Ukuran poster terlalu besar (maksimal 2 MB).';
      case '415':
        return 'Format file tidak didukung. Gunakan JPG, PNG, atau WEBP.';
      case '403':
      case '401':
        return 'Tidak diizinkan mengunggah ke folder ini.';
      case '404':
        return 'File poster tidak ditemukan.';
      case '409':
        return 'File poster dengan nama yang sama sudah ada.';
    }
    if (msg.contains('row-level security') || msg.contains('unauthorized')) {
      return 'Tidak diizinkan mengunggah ke folder ini.';
    }
    if (msg.contains('bucket not found')) {
      return 'Bucket "posters" belum dibuat. Jalankan schema.sql dulu.';
    }
    if (msg.contains('mime')) {
      return 'Format file tidak didukung. Gunakan JPG, PNG, atau WEBP.';
    }
    if (msg.contains('exceeded') || msg.contains('too large')) {
      return 'Ukuran poster terlalu besar (maksimal 2 MB).';
    }
    return 'Gagal mengelola poster. Silakan coba lagi.';
  }
}
