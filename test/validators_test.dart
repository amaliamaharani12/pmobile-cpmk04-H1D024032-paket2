import 'package:flutter_test/flutter_test.dart';
import 'package:watchlist_film/app/utils/validators.dart';

void main() {
  group('Validators', () {
    test('judul wajib diisi dan maksimal 100 karakter', () {
      expect(Validators.judul(''), isNotNull);
      expect(Validators.judul('   '), isNotNull);
      expect(Validators.judul('a' * 101), isNotNull);
      expect(Validators.judul('Spirited Away'), isNull);
    });

    test('genre harus ada di daftar pilihan', () {
      expect(Validators.genre(null), isNotNull);
      expect(Validators.genre('Musikal'), isNotNull);
      expect(Validators.genre('Animasi'), isNull);
    });

    test('tahun harus antara 1900 dan tahun sekarang + 1', () {
      expect(Validators.tahun(''), isNotNull);
      expect(Validators.tahun('abc'), isNotNull);
      expect(Validators.tahun('1899', currentYear: 2026), isNotNull);
      expect(Validators.tahun('2028', currentYear: 2026), isNotNull);
      expect(Validators.tahun('2027', currentYear: 2026), isNull);
      expect(Validators.tahun('1900', currentYear: 2026), isNull);
    });

    test('rating hanya boleh diisi bila sudah ditonton', () {
      expect(Validators.rating(4, sudahDitonton: false), isNotNull);
      expect(Validators.rating(null, sudahDitonton: false), isNull);
      expect(Validators.rating(null, sudahDitonton: true), isNotNull);
      expect(Validators.rating(6, sudahDitonton: true), isNotNull);
      expect(Validators.rating(5, sudahDitonton: true), isNull);
    });

    test('validasi email dan password', () {
      expect(Validators.email('bukan-email'), isNotNull);
      expect(Validators.email('mahasiswa@unsoed.ac.id'), isNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
      expect(Validators.confirmPassword('123456', '654321'), isNotNull);
      expect(Validators.confirmPassword('123456', '123456'), isNull);
    });
  });
}
