import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../models/film.dart';
import '../models/poster_file.dart';
import '../services/film_service.dart';
import '../utils/app_feedback.dart';
import '../utils/error_mapper.dart';
import '../utils/validators.dart';

/// Controller form tambah / ubah film.
class FilmFormController extends GetxController {
  static const int maxPosterBytes = 2 * 1024 * 1024; // 2 MB, sama dengan bucket

  final FilmRepository _repo;
  final ImagePicker _picker;

  FilmFormController(this._repo, {ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final formKey = GlobalKey<FormState>();
  final judulC = TextEditingController();
  final tahunC = TextEditingController();

  final genre = RxnString();
  final sudahDitonton = false.obs;
  final rating = RxnInt();

  /// Poster baru yang dipilih dari galeri (belum diunggah).
  final newPoster = Rxn<PosterFile>();

  /// `true` bila user menghapus poster lama saat mengedit.
  final removePoster = false.obs;

  final isSaving = false.obs;

  /// Film yang sedang diedit, `null` bila mode tambah.
  Film? editing;

  bool get isEdit => editing != null;

  /// URL poster lama yang masih dipakai (untuk preview).
  String? get existingPosterUrl =>
      (removePoster.value || newPoster.value != null) ? null : editing?.posterUrl;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is Film) fillFrom(arg);
  }

  /// Isi form dari film yang akan diedit.
  void fillFrom(Film film) {
    editing = film;
    judulC.text = film.judul;
    tahunC.text = film.tahun.toString();
    genre.value = film.genre;
    sudahDitonton.value = film.sudahDitonton;
    rating.value = film.sudahDitonton ? film.rating : null;
  }

  // ------------------------------------------------------- input form

  void setGenre(String? value) => genre.value = value;

  /// F2: bila diubah ke "belum ditonton", rating dikosongkan.
  void setSudahDitonton(bool value) {
    sudahDitonton.value = value;
    if (!value) rating.value = null;
  }

  /// F2: rating bintang hanya bisa diisi bila sudah ditonton.
  void setRating(int value) {
    if (!sudahDitonton.value) {
      AppFeedback.info('Aktifkan "Sudah ditonton" dulu untuk memberi rating');
      return;
    }
    rating.value = value;
  }

  // ------------------------------------------------------------ poster

  /// F1: pilih poster dari galeri memakai image_picker.
  Future<void> pickPoster() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1620,
        imageQuality: 85,
      );
      if (picked == null) return; // user batal memilih
      final bytes = await picked.readAsBytes();
      if (bytes.lengthInBytes > maxPosterBytes) {
        AppFeedback.error('Ukuran poster terlalu besar (maksimal 2 MB).');
        return;
      }
      newPoster.value = PosterFile(bytes: bytes, fileName: picked.name);
      removePoster.value = false;
    } catch (e) {
      AppFeedback.error('Gagal membuka galeri. Periksa izin akses foto.');
    }
  }

  void clearPoster() {
    newPoster.value = null;
    if (editing?.hasPoster ?? false) removePoster.value = true;
  }

  // ------------------------------------------------------------ simpan

  /// Rakit objek [Film] dari isian form (dipanggil setelah validasi lolos).
  Film buildFilm() {
    final base = editing ??
        Film(judul: '', genre: Film.genres.first, tahun: DateTime.now().year);
    return base.copyWith(
      judul: judulC.text.trim(),
      genre: genre.value,
      tahun: int.parse(tahunC.text.trim()),
      sudahDitonton: sudahDitonton.value,
      rating: rating.value,
      clearRating: !sudahDitonton.value || rating.value == null,
    );
  }

  /// Validasi tambahan di luar FormField (dipakai juga oleh unit test).
  String? validateAll() {
    return Validators.judul(judulC.text) ??
        Validators.genre(genre.value) ??
        Validators.tahun(tahunC.text) ??
        Validators.rating(rating.value, sudahDitonton: sudahDitonton.value);
  }

  Future<void> save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final formValid = formKey.currentState?.validate() ?? false;
    final error = validateAll();
    if (!formValid || error != null) {
      AppFeedback.error(error ?? 'Periksa kembali isian form.');
      return;
    }

    isSaving.value = true;
    try {
      final film = buildFilm();
      if (isEdit) {
        await _repo.updateFilm(
          film,
          newPoster: newPoster.value,
          removePoster: removePoster.value,
        );
        AppFeedback.back(true);
        AppFeedback.success('Perubahan "${film.judul}" disimpan');
      } else {
        await _repo.createFilm(film, poster: newPoster.value);
        AppFeedback.back(true);
        AppFeedback.success('"${film.judul}" ditambahkan ke koleksi');
      }
    } catch (e) {
      AppFeedback.error(ErrorMapper.message(e));
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    judulC.dispose();
    tahunC.dispose();
    super.onClose();
  }
}
