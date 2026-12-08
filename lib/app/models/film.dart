/// Model data untuk tabel `public.film`.
///
/// Setiap model wajib punya `fromJson`, `toJson`, dan `copyWith`.
class Film {
  /// Pilihan genre, sama persis dengan CHECK constraint di schema.sql.
  static const List<String> genres = [
    'Aksi',
    'Drama',
    'Komedi',
    'Horor',
    'Animasi',
    'Dokumenter',
  ];

  final int? id;
  final String? userId;
  final String judul;
  final String genre;
  final int tahun;
  final int? rating;
  final bool sudahDitonton;
  final String? posterUrl;
  final DateTime? createdAt;

  const Film({
    this.id,
    this.userId,
    required this.judul,
    required this.genre,
    required this.tahun,
    this.rating,
    this.sudahDitonton = false,
    this.posterUrl,
    this.createdAt,
  });

  bool get hasPoster => posterUrl != null && posterUrl!.isNotEmpty;

  factory Film.fromJson(Map<String, dynamic> json) {
    return Film(
      id: (json['id'] as num?)?.toInt(),
      userId: json['user_id'] as String?,
      judul: (json['judul'] as String?) ?? '',
      genre: (json['genre'] as String?) ?? genres.first,
      tahun: (json['tahun'] as num?)?.toInt() ?? DateTime.now().year,
      rating: (json['rating'] as num?)?.toInt(),
      sudahDitonton: (json['sudah_ditonton'] as bool?) ?? false,
      posterUrl: json['poster_url'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'] as String),
    );
  }

  /// JSON lengkap (termasuk kolom yang diisi server bila ada).
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      'judul': judul,
      'genre': genre,
      'tahun': tahun,
      'rating': rating,
      'sudah_ditonton': sudahDitonton,
      'poster_url': posterUrl,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  /// JSON untuk insert/update. Kolom `id`, `user_id`, dan `created_at`
  /// tidak dikirim karena diisi otomatis oleh database
  /// (`user_id default auth.uid()`).
  Map<String, dynamic> toWriteJson() {
    return {
      'judul': judul.trim(),
      'genre': genre,
      'tahun': tahun,
      'rating': sudahDitonton ? rating : null,
      'sudah_ditonton': sudahDitonton,
      'poster_url': posterUrl,
    };
  }

  /// Salin objek dengan sebagian nilai diganti.
  /// Karena `rating` dan `posterUrl` boleh null, gunakan
  /// `clearRating` / `clearPoster` untuk mengosongkannya.
  Film copyWith({
    int? id,
    String? userId,
    String? judul,
    String? genre,
    int? tahun,
    int? rating,
    bool clearRating = false,
    bool? sudahDitonton,
    String? posterUrl,
    bool clearPoster = false,
    DateTime? createdAt,
  }) {
    return Film(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      judul: judul ?? this.judul,
      genre: genre ?? this.genre,
      tahun: tahun ?? this.tahun,
      rating: clearRating ? null : (rating ?? this.rating),
      sudahDitonton: sudahDitonton ?? this.sudahDitonton,
      posterUrl: clearPoster ? null : (posterUrl ?? this.posterUrl),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Film &&
        other.id == id &&
        other.userId == userId &&
        other.judul == judul &&
        other.genre == genre &&
        other.tahun == tahun &&
        other.rating == rating &&
        other.sudahDitonton == sudahDitonton &&
        other.posterUrl == posterUrl &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(id, userId, judul, genre, tahun, rating,
      sudahDitonton, posterUrl, createdAt);

  @override
  String toString() => 'Film(id: $id, judul: $judul, tahun: $tahun, '
      'genre: $genre, rating: $rating, sudahDitonton: $sudahDitonton)';
}
