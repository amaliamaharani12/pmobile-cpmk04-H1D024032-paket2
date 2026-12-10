import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:watchlist_film/app/controllers/film_form_controller.dart';
import 'package:watchlist_film/app/controllers/film_list_controller.dart';
import 'package:watchlist_film/app/models/film.dart';
import 'package:watchlist_film/app/models/film_sort.dart';
import 'package:watchlist_film/app/models/poster_file.dart';
import 'package:watchlist_film/app/services/film_service.dart';

/// Repository palsu di memori untuk unit test controller tanpa jaringan.
class FakeFilmRepository implements FilmRepository {
  final List<Film> store = [];
  Object? nextError;
  int fetchCalls = 0;

  @override
  Future<List<Film>> fetchFilms({
    required bool sudahDitonton,
    String keyword = '',
    FilmSort sort = const FilmSort(),
    int page = 0,
    int pageSize = FilmRepository.pageSize,
  }) async {
    fetchCalls++;
    if (nextError != null) {
      final e = nextError!;
      nextError = null;
      throw e;
    }

    var filtered = store.where((f) => f.sudahDitonton == sudahDitonton);
    final q = keyword.trim().toLowerCase();
    if (q.isNotEmpty) {
      filtered = filtered.where((f) => f.judul.toLowerCase().contains(q));
    }

    final list = filtered.toList();
    list.sort((a, b) {
      int cmp;
      switch (sort.field) {
        case FilmSortField.judul:
          cmp = a.judul.compareTo(b.judul);
          break;
        case FilmSortField.tahun:
          cmp = a.tahun.compareTo(b.tahun);
          break;
        case FilmSortField.rating:
          cmp = (a.rating ?? 0).compareTo(b.rating ?? 0);
          break;
        case FilmSortField.terbaru:
          cmp = (a.id ?? 0).compareTo(b.id ?? 0);
          break;
      }
      return sort.ascending ? cmp : -cmp;
    });

    final start = page * pageSize;
    if (start >= list.length) return [];
    final end = (start + pageSize).clamp(0, list.length);
    return list.sublist(start, end);
  }

  @override
  Future<Film> fetchById(int id) async =>
      store.firstWhere((f) => f.id == id);

  @override
  Future<Film> createFilm(Film film, {PosterFile? poster}) async {
    final created = film.copyWith(id: store.length + 1);
    store.add(created);
    return created;
  }

  @override
  Future<Film> updateFilm(
    Film film, {
    PosterFile? newPoster,
    bool removePoster = false,
  }) async {
    final idx = store.indexWhere((f) => f.id == film.id);
    if (idx != -1) store[idx] = film;
    return film;
  }

  @override
  Future<void> deleteFilm(Film film) async {
    store.removeWhere((f) => f.id == film.id);
  }
}

void main() {
  late FakeFilmRepository repo;

  setUp(() {
    Get.testMode = true;
    repo = FakeFilmRepository();
    for (var i = 1; i <= 15; i++) {
      repo.store.add(Film(
        id: i,
        judul: 'Watchlist $i',
        genre: 'Drama',
        tahun: 2010 + i,
        sudahDitonton: false,
      ));
    }
    repo.store.add(const Film(
      id: 100,
      judul: 'Spirited Away',
      genre: 'Animasi',
      tahun: 2001,
      rating: 5,
      sudahDitonton: true,
    ));
  });

  tearDown(Get.reset);

  group('FilmListController', () {
    test('memuat 10 film per halaman lalu loadMore menambah sisa data', () async {
      final c = FilmListController(repo);
      c.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(c.films.length, 10);
      expect(c.hasMore.value, isTrue);

      await c.loadMore();
      expect(c.films.length, 15);
      expect(c.hasMore.value, isFalse);

      c.onClose();
    });

    test('changeTab ke Sudah Ditonton dan hapus film berjalan benar', () async {
      final c = FilmListController(repo);
      c.onInit();
      await Future<void>.delayed(Duration.zero);

      c.changeTab(1);
      await Future<void>.delayed(Duration.zero);

      expect(c.sudahDitonton, isTrue);
      expect(c.films.length, 1);
      expect(c.films.first.judul, 'Spirited Away');

      final deleted = await c.deleteFilm(c.films.first);
      expect(deleted, isTrue);
      expect(c.films, isEmpty);

      c.onClose();
    });

    test('error saat fetch mengisi errorMessage berbahasa Indonesia', () async {
      repo.nextError = const PostgrestException(message: 'denied', code: '42501');
      final c = FilmListController(repo);
      c.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(c.errorMessage.value,
          'Akses ditolak. Kamu hanya bisa mengubah data milikmu sendiri.');
      expect(c.films, isEmpty);

      c.onClose();
    });
  });

  group('FilmFormController', () {
    test('rating dikosongkan otomatis saat status diubah ke belum ditonton', () {
      final c = FilmFormController(repo);
      c.setSudahDitonton(true);
      c.setRating(4);
      expect(c.rating.value, 4);

      c.setSudahDitonton(false);
      expect(c.rating.value, isNull);

      c.setRating(5); // diabaikan karena belum ditonton
      expect(c.rating.value, isNull);

      c.onClose();
    });
  });
}
