import '../models/film.dart';

/// Kumpulan validator form.
///
/// Aturan di sini SAMA dengan CHECK constraint di `supabase/schema.sql`,
/// sehingga validasi dijaga di dua tempat: aplikasi dan database.
/// Setiap fungsi mengembalikan `null` bila valid, atau pesan error
/// berbahasa Indonesia bila tidak valid.
class Validators {
  Validators._();

  static const int judulMaxLength = 100;
  static const int tahunMin = 1900;
  static const int passwordMinLength = 6;

  static final RegExp _emailRegex =
      RegExp(r'^[\w.+-]+@([\w-]+\.)+[A-Za-z]{2,}$');

  // ------------------------------------------------------------- Film

  /// film.judul: wajib, 1-100 karakter (setelah di-trim).
  static String? judul(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Judul film wajib diisi';
    if (v.length > judulMaxLength) {
      return 'Judul maksimal $judulMaxLength karakter';
    }
    return null;
  }

  /// film.genre: wajib, salah satu dari pilihan dropdown.
  static String? genre(String? value) {
    if (value == null || value.isEmpty) return 'Pilih genre film';
    if (!Film.genres.contains(value)) return 'Genre tidak valid';
    return null;
  }

  /// film.tahun: angka, 1900 s.d. tahun sekarang + 1.
  /// [currentYear] bisa diisi saat unit test agar hasilnya pasti.
  static String? tahun(String? value, {int? currentYear}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Tahun rilis wajib diisi';
    final tahun = int.tryParse(v);
    if (tahun == null) return 'Tahun harus berupa angka';
    final maxTahun = (currentYear ?? DateTime.now().year) + 1;
    if (tahun < tahunMin || tahun > maxTahun) {
      return 'Tahun harus antara $tahunMin dan $maxTahun';
    }
    return null;
  }

  /// film.rating: 1-5 bintang. Wajib bila sudah ditonton,
  /// dan harus kosong bila belum ditonton (F2).
  static String? rating(int? rating, {required bool sudahDitonton}) {
    if (!sudahDitonton) {
      return rating == null
          ? null
          : 'Rating hanya bisa diisi bila film sudah ditonton';
    }
    if (rating == null) return 'Beri rating 1 sampai 5 bintang';
    if (rating < 1 || rating > 5) return 'Rating harus 1 sampai 5 bintang';
    return null;
  }

  // ------------------------------------------------------------- Auth

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email wajib diisi';
    if (!_emailRegex.hasMatch(v)) return 'Format email tidak valid';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password wajib diisi';
    if (v.length < passwordMinLength) {
      return 'Password minimal $passwordMinLength karakter';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Ulangi password';
    if (value != password) return 'Password tidak sama';
    return null;
  }
}
