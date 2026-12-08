import 'dart:convert';
import 'dart:typed_data';

/// File poster hasil pilihan dari galeri (image_picker) yang belum diunggah.
/// Disimpan sebagai bytes agar bisa dipakai di Android, iOS, maupun Web.
class PosterFile {
  final Uint8List bytes;
  final String fileName;

  const PosterFile({required this.bytes, required this.fileName});

  factory PosterFile.fromJson(Map<String, dynamic> json) {
    return PosterFile(
      bytes: base64Decode(json['bytes'] as String),
      fileName: json['file_name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'file_name': fileName,
        'bytes': base64Encode(bytes),
      };

  /// Ekstensi file dalam huruf kecil, default `jpg`.
  String get extension {
    final dot = fileName.lastIndexOf('.');
    if (dot == -1 || dot == fileName.length - 1) return 'jpg';
    final ext = fileName.substring(dot + 1).toLowerCase();
    return ext == 'jpeg' ? 'jpg' : ext;
  }

  /// MIME type untuk header upload ke Supabase Storage.
  String get contentType {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }

  PosterFile copyWith({Uint8List? bytes, String? fileName}) {
    return PosterFile(
      bytes: bytes ?? this.bytes,
      fileName: fileName ?? this.fileName,
    );
  }
}
