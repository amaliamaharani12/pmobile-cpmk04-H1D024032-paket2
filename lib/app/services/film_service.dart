import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/film.dart';
import '../models/film_sort.dart';
import '../models/poster_file.dart';
import 'storage_service.dart';

/// Kontrak akses data film.
///
/// Controller bergantung pada kontrak ini (bukan langsung ke Supabase),
/// sehingga di unit test controller bisa diberi repository palsu.
abstract class FilmRepository {
  static const int pageSize = 10;

  /// Ambil satu halaman daftar film milik user yang login.
  /// - [sudahDitonton]: tab Watchlist (false) / Sudah Ditonton (true)  (F2)
  /// - [keyword]: pencarian judul di server dengan `.ilike()`
  /// - [sort]: urutan di server dengan `.order()`                     (F3)
  /// - [page]: dimulai dari 0, 10 data per halaman dengan `.range()`
  Future<List<Film>> fetchFilms({
    required bool sudahDitonton,
    String keyword = '',
    FilmSort sort = const FilmSort(),
    int page = 0,
    int pageSize = FilmRepository.pageSize,
  });

  Future<Film> fetchById(int id);

  Future<Film> createFilm(Film film, {PosterFile? poster});

  Future<Film> updateFilm(
    Film film, {
    PosterFile? newPoster,
    bool removePoster = false,
  });

  Future<void> deleteFilm(Film film);
}

/// Implementasi [FilmRepository] memakai Supabase (PostgREST + Storage).
class FilmService extends GetxService implements FilmRepository {
  static const String table = 'film';

  final StorageService _storage;

  FilmService(this._storage);

  SupabaseClient get _client => Supabase.instance.client;

  @override
  Future<List<Film>> fetchFilms({
    required bool sudahDitonton,
    String keyword = '',
    FilmSort sort = const FilmSort(),
    int page = 0,
    int pageSize = FilmRepository.pageSize,
  }) async {
    final from = page * pageSize;
    final to = from + pageSize - 1;

    // Filter user_id tidak perlu ditulis: RLS di database otomatis hanya
    // mengembalikan baris dengan auth.uid() = user_id.
    var query = _client.from(table).select().eq('sudah_ditonton', sudahDitonton);

    final q = keyword.trim();
    if (q.isNotEmpty) {
      query = query.ilike('judul', '%$q%');
    }

    final data = await query
        .order(sort.field.column, ascending: sort.ascending, nullsFirst: false)
        .order('id', ascending: false) // urutan stabil untuk pagination
        .range(from, to);

    return data.map(Film.fromJson).toList();
  }

  @override
  Future<Film> fetchById(int id) async {
    final data = await _client.from(table).select().eq('id', id).single();
    return Film.fromJson(data);
  }

  @override
  Future<Film> createFilm(Film film, {PosterFile? poster}) async {
    String? uploadedUrl;
    if (poster != null) {
      uploadedUrl = await _storage.uploadPoster(poster);
    }
    try {
      final payload = film.copyWith(posterUrl: uploadedUrl).toWriteJson();
      final data = await _client.from(table).insert(payload).select().single();
      return Film.fromJson(data);
    } catch (_) {
      // Insert gagal (misal judul duplikat) -> poster yang baru diunggah
      // dihapus lagi agar tidak jadi file yatim di Storage.
      if (uploadedUrl != null) {
        await _safeDeletePoster(uploadedUrl);
      }
      rethrow;
    }
  }

  @override
  Future<Film> updateFilm(
    Film film, {
    PosterFile? newPoster,
    bool removePoster = false,
  }) async {
    if (film.id == null) {
      throw ArgumentError('Film belum punya id');
    }
    final oldPosterUrl = film.posterUrl;

    String? uploadedUrl;
    if (newPoster != null) {
      uploadedUrl = await _storage.uploadPoster(newPoster);
    }

    Film toSave = film;
    if (uploadedUrl != null) {
      toSave = film.copyWith(posterUrl: uploadedUrl);
    } else if (removePoster) {
      toSave = film.copyWith(clearPoster: true);
    }

    try {
      final data = await _client
          .from(table)
          .update(toSave.toWriteJson())
          .eq('id', film.id!)
          .select()
          .single();

      // F1: poster lama dihapus setelah diganti atau dihapus dari form.
      final posterChanged = uploadedUrl != null || removePoster;
      if (posterChanged && oldPosterUrl != null) {
        await _safeDeletePoster(oldPosterUrl);
      }
      return Film.fromJson(data);
    } catch (_) {
      if (uploadedUrl != null) {
        await _safeDeletePoster(uploadedUrl);
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteFilm(Film film) async {
    if (film.id == null) return;
    await _client.from(table).delete().eq('id', film.id!);
    // F1: poster ikut dihapus saat film dihapus.
    await _safeDeletePoster(film.posterUrl);
  }

  /// Hapus poster tanpa menggagalkan aksi utama bila penghapusan gagal.
  Future<void> _safeDeletePoster(String? url) async {
    try {
      await _storage.deletePosterByUrl(url);
    } catch (e) {
      Get.log('Gagal menghapus poster lama: $e', isError: true);
    }
  }
}
