import 'package:get/get.dart';

import '../models/film.dart';
import '../models/film_sort.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/film_service.dart';
import '../utils/app_feedback.dart';
import '../utils/error_mapper.dart';

/// Controller halaman daftar film (grid poster).
///
/// Menangani: tab Watchlist / Sudah Ditonton (F2), pencarian di server,
/// urutan (F3), pull-to-refresh, muat lebih banyak (10 per halaman),
/// hapus, dan logout.
class FilmListController extends GetxController {
  final FilmRepository _repo;
  final AuthService? _auth;

  FilmListController(this._repo, [this._auth]);

  // ------------------------------------------------------------ state
  final films = <Film>[].obs;
  final isLoading = false.obs; // muat halaman pertama
  final isLoadingMore = false.obs; // muat halaman berikutnya
  final hasMore = true.obs;
  final errorMessage = RxnString();

  /// 0 = Watchlist (belum ditonton), 1 = Sudah Ditonton.
  final tabIndex = 0.obs;
  final keyword = ''.obs;
  final sort = const FilmSort().obs;

  int _page = 0;

  /// Penanda request terakhir agar respons lama (misal saat mengetik cepat
  /// atau ganti tab) tidak menimpa hasil yang lebih baru.
  int _requestId = 0;

  bool get sudahDitonton => tabIndex.value == 1;
  String get userEmail => _auth?.email ?? '';

  @override
  void onInit() {
    super.onInit();
    // Pencarian dijalankan 500 ms setelah user berhenti mengetik.
    debounce<String>(keyword, (_) => loadFirstPage(),
        time: const Duration(milliseconds: 500));
    loadFirstPage();
  }

  // ------------------------------------------------------------ query

  /// Muat ulang dari halaman pertama.
  /// [showLoader] = false dipakai saat pull-to-refresh agar grid tetap tampil.
  Future<void> loadFirstPage({bool showLoader = true}) async {
    final requestId = ++_requestId;
    if (showLoader) isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _repo.fetchFilms(
        sudahDitonton: sudahDitonton,
        keyword: keyword.value,
        sort: sort.value,
        page: 0,
      );
      if (requestId != _requestId) return;
      _page = 0;
      films.assignAll(result);
      hasMore.value = result.length == FilmRepository.pageSize;
    } catch (e) {
      if (requestId != _requestId) return;
      films.clear();
      hasMore.value = false;
      errorMessage.value = ErrorMapper.message(e);
    } finally {
      if (requestId == _requestId) isLoading.value = false;
    }
  }

  /// Dipanggil oleh RefreshIndicator (tarik layar ke bawah).
  Future<void> refreshList() => loadFirstPage(showLoader: films.isEmpty);

  /// Muat 10 data berikutnya memakai `.range()` di service.
  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    if (errorMessage.value != null) return;

    final requestId = _requestId;
    isLoadingMore.value = true;
    try {
      final nextPage = _page + 1;
      final result = await _repo.fetchFilms(
        sudahDitonton: sudahDitonton,
        keyword: keyword.value,
        sort: sort.value,
        page: nextPage,
      );
      if (requestId != _requestId) return;
      _page = nextPage;
      films.addAll(result);
      hasMore.value = result.length == FilmRepository.pageSize;
    } catch (e) {
      if (requestId == _requestId) AppFeedback.error(ErrorMapper.message(e));
    } finally {
      isLoadingMore.value = false;
    }
  }

  void changeTab(int index) {
    if (tabIndex.value == index) return;
    tabIndex.value = index;
    loadFirstPage();
  }

  void onKeywordChanged(String value) => keyword.value = value;

  void changeSort(FilmSort value) {
    if (sort.value == value) return;
    sort.value = value;
    loadFirstPage();
  }

  // ------------------------------------------------------------ aksi

  /// Hapus film. Konfirmasi (Get.dialog) ditampilkan oleh view sebelum
  /// method ini dipanggil.
  Future<bool> deleteFilm(Film film) async {
    try {
      await _repo.deleteFilm(film);
      films.removeWhere((f) => f.id == film.id);
      AppFeedback.success('"${film.judul}" dihapus dari koleksi');
      return true;
    } catch (e) {
      AppFeedback.error(ErrorMapper.message(e));
      return false;
    }
  }

  Future<void> openDetail(Film film) async {
    final changed = await Get.toNamed(Routes.filmDetail, arguments: film);
    if (changed == true) await loadFirstPage(showLoader: false);
  }

  Future<void> openAddForm() async {
    final changed = await Get.toNamed(Routes.filmForm);
    if (changed == true) await loadFirstPage(showLoader: false);
  }

  Future<void> logout() async {
    try {
      await _auth?.logout();
      Get.offAllNamed(Routes.login);
      AppFeedback.success('Kamu sudah logout. Sampai jumpa!');
    } catch (e) {
      AppFeedback.error(ErrorMapper.message(e));
    }
  }
}
