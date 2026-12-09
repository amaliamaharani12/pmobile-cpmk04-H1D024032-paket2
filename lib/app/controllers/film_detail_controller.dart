import 'package:get/get.dart';

import '../models/film.dart';
import '../routes/app_routes.dart';
import '../services/film_service.dart';
import '../utils/app_feedback.dart';
import '../utils/error_mapper.dart';

/// Controller halaman detail film.
class FilmDetailController extends GetxController {
  final FilmRepository _repo;

  FilmDetailController(this._repo);

  final film = Rxn<Film>();
  final isLoading = false.obs;
  final isDeleting = false.obs;
  final errorMessage = RxnString();

  /// `true` bila ada perubahan (ubah/hapus) agar daftar dimuat ulang.
  bool _changed = false;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is Film) {
      // Tampilkan data dari daftar dulu, lalu ambil versi terbaru dari server.
      film.value = arg;
      if (arg.id != null) reload(silent: true);
    } else {
      errorMessage.value = 'Data film tidak ditemukan.';
    }
  }

  Future<void> reload({bool silent = false}) async {
    final id = film.value?.id;
    if (id == null) return;
    if (!silent) isLoading.value = true;
    errorMessage.value = null;
    try {
      film.value = await _repo.fetchById(id);
    } catch (e) {
      // Bila sudah ada data dari daftar, cukup beri tahu lewat snackbar.
      if (silent && film.value != null) {
        AppFeedback.error(ErrorMapper.message(e));
      } else {
        errorMessage.value = ErrorMapper.message(e);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openEdit() async {
    final current = film.value;
    if (current == null) return;
    final changed = await Get.toNamed(Routes.filmForm, arguments: current);
    if (changed == true) {
      _changed = true;
      await reload(silent: true);
    }
  }

  /// Dipanggil setelah user menyetujui dialog konfirmasi hapus.
  Future<void> delete() async {
    final current = film.value;
    if (current == null) return;
    isDeleting.value = true;
    try {
      await _repo.deleteFilm(current);
      AppFeedback.back(true);
      AppFeedback.success('"${current.judul}" dihapus dari koleksi');
    } catch (e) {
      AppFeedback.error(ErrorMapper.message(e));
    } finally {
      isDeleting.value = false;
    }
  }

  void close() => AppFeedback.back(_changed);
}
