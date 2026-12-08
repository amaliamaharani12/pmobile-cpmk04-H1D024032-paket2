/// Pilihan kolom pengurutan daftar film (F3).
/// Pengurutan dijalankan di server memakai `.order()` Supabase.
enum FilmSortField {
  terbaru('created_at', 'Terbaru ditambahkan'),
  judul('judul', 'Judul'),
  tahun('tahun', 'Tahun rilis'),
  rating('rating', 'Rating');

  const FilmSortField(this.column, this.label);

  /// Nama kolom di tabel `film`.
  final String column;

  /// Teks yang tampil di UI.
  final String label;
}

/// Kombinasi kolom + arah urutan.
class FilmSort {
  final FilmSortField field;
  final bool ascending;

  const FilmSort({this.field = FilmSortField.terbaru, this.ascending = false});

  factory FilmSort.fromJson(Map<String, dynamic> json) {
    return FilmSort(
      field: FilmSortField.values.firstWhere(
        (f) => f.name == json['field'],
        orElse: () => FilmSortField.terbaru,
      ),
      ascending: (json['ascending'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'field': field.name,
        'ascending': ascending,
      };

  FilmSort copyWith({FilmSortField? field, bool? ascending}) {
    return FilmSort(
      field: field ?? this.field,
      ascending: ascending ?? this.ascending,
    );
  }

  String get directionLabel {
    switch (field) {
      case FilmSortField.judul:
        return ascending ? 'A ke Z' : 'Z ke A';
      case FilmSortField.terbaru:
        return ascending ? 'Terlama dulu' : 'Terbaru dulu';
      case FilmSortField.tahun:
      case FilmSortField.rating:
        return ascending ? 'Naik' : 'Turun';
    }
  }

  @override
  bool operator ==(Object other) =>
      other is FilmSort && other.field == field && other.ascending == ascending;

  @override
  int get hashCode => Object.hash(field, ascending);
}
