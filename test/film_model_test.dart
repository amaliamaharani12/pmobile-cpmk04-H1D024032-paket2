import 'package:flutter_test/flutter_test.dart';
import 'package:watchlist_film/app/models/film.dart';
import 'package:watchlist_film/app/services/storage_service.dart';

void main() {
  group('Film model', () {
    test('fromJson dan toJson menjaga semua field dengan benar', () {
      final json = {
        'id': 7,
        'user_id': 'user-123',
        'judul': 'Spirited Away',
        'genre': 'Animasi',
        'tahun': 2001,
        'rating': 5,
        'sudah_ditonton': true,
        'poster_url': 'https://example.supabase.co/storage/v1/object/public/posters/user-123/a.jpg',
        'created_at': '2026-12-10T10:00:00.000Z',
      };

      final film = Film.fromJson(json);

      expect(film.id, 7);
      expect(film.userId, 'user-123');
      expect(film.judul, 'Spirited Away');
      expect(film.genre, 'Animasi');
      expect(film.tahun, 2001);
      expect(film.rating, 5);
      expect(film.sudahDitonton, isTrue);
      expect(film.hasPoster, isTrue);
      expect(film.toJson(), equals(json));
    });

    test('toWriteJson mengosongkan rating bila belum ditonton', () {
      const film = Film(
        judul: '  Your Name  ',
        genre: 'Animasi',
        tahun: 2016,
        rating: 5,
        sudahDitonton: false,
      );

      final write = film.toWriteJson();
      expect(write['judul'], 'Your Name');
      expect(write['rating'], isNull);
      expect(write['sudah_ditonton'], isFalse);
    });

    test('copyWith mendukung clearRating dan clearPoster', () {
      const film = Film(
        id: 1,
        judul: 'Inception',
        genre: 'Aksi',
        tahun: 2010,
        rating: 5,
        sudahDitonton: true,
        posterUrl: 'https://example.com/p.jpg',
      );

      final updated = film.copyWith(
        sudahDitonton: false,
        clearRating: true,
        clearPoster: true,
      );

      expect(updated.sudahDitonton, isFalse);
      expect(updated.rating, isNull);
      expect(updated.posterUrl, isNull);
      expect(updated.judul, 'Inception');
    });
  });

  group('StorageService.pathFromPublicUrl', () {
    test('mengekstrak path folder user_id dari URL publik Supabase', () {
      const url =
          'https://abc.supabase.co/storage/v1/object/public/posters/uid-1/1700.jpg?t=1';
      expect(StorageService.pathFromPublicUrl(url), 'uid-1/1700.jpg');
      expect(StorageService.pathFromPublicUrl(null), isNull);
      expect(StorageService.pathFromPublicUrl('https://other.com/x.jpg'), isNull);
    });
  });
}
