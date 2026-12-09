import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/poster_file.dart';

/// Service Supabase Storage untuk poster film (F1).
///
/// Struktur path di bucket `posters`:  `<user_id>/<timestamp>.<ext>`
/// Folder pertama = user_id, sehingga storage policy
/// `(storage.foldername(name))[1] = auth.uid()::text` membatasi user
/// hanya bisa mengunggah / menghapus file di foldernya sendiri.
class StorageService extends GetxService {
  static const String bucket = 'posters';

  SupabaseClient get _client => Supabase.instance.client;

  /// Unggah poster lalu kembalikan URL publiknya.
  Future<String> uploadPoster(PosterFile poster) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw AuthSessionMissingException();
    }
    final path = '$uid/${DateTime.now().millisecondsSinceEpoch}.${poster.extension}';

    await _client.storage.from(bucket).uploadBinary(
          path,
          poster.bytes,
          fileOptions: FileOptions(
            contentType: poster.contentType,
            cacheControl: '3600',
            upsert: false,
          ),
        );

    return _client.storage.from(bucket).getPublicUrl(path);
  }

  /// Hapus poster berdasarkan URL publiknya. Aman dipanggil dengan URL
  /// null / bukan dari bucket ini (akan diabaikan).
  Future<void> deletePosterByUrl(String? url) async {
    final path = pathFromPublicUrl(url);
    if (path == null) return;
    await _client.storage.from(bucket).remove([path]);
  }

  /// Ambil path objek dari URL publik Supabase Storage.
  /// Contoh:
  ///   https://xyz.supabase.co/storage/v1/object/public/posters/uid/123.jpg
  ///   -> uid/123.jpg
  static String? pathFromPublicUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    const marker = '/object/public/$bucket/';
    final index = url.indexOf(marker);
    if (index == -1) return null;
    var path = url.substring(index + marker.length);
    final query = path.indexOf('?');
    if (query != -1) path = path.substring(0, query);
    path = Uri.decodeComponent(path);
    return path.isEmpty ? null : path;
  }
}
