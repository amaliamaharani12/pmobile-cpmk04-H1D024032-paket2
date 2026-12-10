import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:watchlist_film/app/utils/error_mapper.dart';

void main() {
  group('ErrorMapper', () {
    test('menerjemahkan kode 23505 menjadi pesan judul duplikat', () {
      const err = PostgrestException(
        message: 'duplicate key value violates unique constraint',
        code: '23505',
      );
      expect(ErrorMapper.message(err), 'Film sudah ada di koleksi.');
    });

    test('menerjemahkan AuthException kredensial salah ke bahasa Indonesia', () {
      const err = AuthException(
        'Invalid login credentials',
        code: 'invalid_credentials',
      );
      expect(ErrorMapper.message(err), 'Email atau password salah.');
    });

    test('menerjemahkan StorageException 413 dan error jaringan', () {
      const tooLarge = StorageException('Payload too large', statusCode: '413');
      expect(
        ErrorMapper.message(tooLarge),
        'Ukuran poster terlalu besar (maksimal 2 MB).',
      );

      final network = http.ClientException('Failed host lookup');
      expect(ErrorMapper.message(network), ErrorMapper.noInternet);
    });
  });
}
