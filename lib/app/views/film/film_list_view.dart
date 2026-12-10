import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/film_list_controller.dart';
import '../../models/film.dart';
import '../../models/film_sort.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../widgets/cat_face.dart';
import '../widgets/dialogs.dart';
import '../widgets/film_widgets.dart';
import '../widgets/pastel_widgets.dart';
import '../widgets/state_views.dart';

/// Halaman daftar film berbentuk grid poster.
class FilmListView extends GetView<FilmListController> {
  const FilmListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: GradientBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(controller: controller),
              const SizedBox(height: 14),
              _SearchAndSort(controller: controller),
              const SizedBox(height: 14),
              _Tabs(controller: controller),
              const SizedBox(height: 8),
              Expanded(child: _Body(controller: controller)),
            ],
          ),
        ),
      ),
      floatingActionButton: _AddButton(onPressed: controller.openAddForm),
    );
  }
}

// ---------------------------------------------------------------- header

class _Header extends StatelessWidget {
  final FilmListController controller;

  const _Header({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
      child: Row(
        children: [
          const CatBadge(size: 54),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kitty Watchlist', style: AppTheme.display(size: 24)),
                Text(
                  controller.userEmail.isEmpty
                      ? 'Koleksi film kamu'
                      : controller.userEmail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.inkSoft, fontSize: 13),
                ),
              ],
            ),
          ),
          GlassIconButton(
            icon: Icons.logout_rounded,
            tooltip: 'Logout',
            onPressed: () async {
              if (await showLogoutConfirmDialog()) controller.logout();
            },
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------ search + sort (F3)

class _SearchAndSort extends StatefulWidget {
  final FilmListController controller;

  const _SearchAndSort({required this.controller});

  @override
  State<_SearchAndSort> createState() => _SearchAndSortState();
}

class _SearchAndSortState extends State<_SearchAndSort> {
  final _searchC = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchC.text = widget.controller.keyword.value;
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.purple.withValues(alpha: 0.14),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _searchC,
                builder: (context, value, _) => TextField(
                  controller: _searchC,
                  onChanged: c.onKeywordChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari judul film...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: value.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchC.clear();
                              c.onKeywordChanged('');
                            },
                          ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            decoration: BoxDecoration(
              gradient: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.purple.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: IconButton(
              tooltip: 'Urutkan',
              padding: const EdgeInsets.all(14),
              icon: const Icon(Icons.swap_vert_rounded, color: Colors.white),
              onPressed: () => _showSortSheet(c),
            ),
          ),
        ],
      ),
    );
  }

  void _showSortSheet(FilmListController c) {
    Get.bottomSheet(
      _SortSheet(controller: c),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      isScrollControlled: true,
    );
  }
}

class _SortSheet extends StatelessWidget {
  final FilmListController controller;

  const _SortSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Obx(() {
          final current = controller.sort.value;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.purpleSoft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Row(
                children: [
                  const CatFace(size: 36, mood: CatMood.wink),
                  const SizedBox(width: 10),
                  Text('Urutkan film', style: AppTheme.display(size: 22)),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Berdasarkan',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: AppColors.inkSoft)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: FilmSortField.values.map((f) {
                  final selected = current.field == f;
                  return ChoiceChip(
                    label: Text(f.label),
                    selected: selected,
                    showCheckmark: false,
                    avatar: Icon(_iconFor(f),
                        size: 18,
                        color: selected ? Colors.white : AppColors.ink),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.ink,
                    ),
                    selectedColor: const Color(0xFF9D85F0),
                    backgroundColor: AppColors.purpleSoft,
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    onSelected: (_) {
                      controller.changeSort(current.copyWith(
                        field: f,
                        // judul default A-Z, lainnya default turun
                        ascending: f == FilmSortField.judul,
                      ));
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const Text('Arah',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: AppColors.inkSoft)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: AppColors.pinkSoft,
                    selectedForegroundColor: AppColors.ink,
                  ),
                  segments: [
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.arrow_upward_rounded),
                      label: Text(current.copyWith(ascending: true).directionLabel),
                    ),
                    ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.arrow_downward_rounded),
                      label:
                          Text(current.copyWith(ascending: false).directionLabel),
                    ),
                  ],
                  selected: {current.ascending},
                  onSelectionChanged: (s) =>
                      controller.changeSort(current.copyWith(ascending: s.first)),
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(
                label: 'Selesai',
                height: 50,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          );
        }),
      ),
    );
  }

  IconData _iconFor(FilmSortField f) {
    switch (f) {
      case FilmSortField.terbaru:
        return Icons.schedule_rounded;
      case FilmSortField.judul:
        return Icons.sort_by_alpha_rounded;
      case FilmSortField.tahun:
        return Icons.calendar_month_rounded;
      case FilmSortField.rating:
        return Icons.star_rounded;
    }
  }
}

// -------------------------------------------------------------- tabs (F2)

class _Tabs extends StatelessWidget {
  final FilmListController controller;

  const _Tabs({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white),
            ),
            child: Obx(
              () => Row(
                children: [
                  _tab(0, 'Watchlist', Icons.bookmark_rounded),
                  _tab(1, 'Sudah Ditonton', Icons.check_circle_rounded),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final s = controller.sort.value;
            return Row(
              children: [
                const Icon(Icons.pets_rounded,
                    size: 14, color: AppColors.inkSoft),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Urut: ${s.field.label} (${s.directionLabel})',
                    style: const TextStyle(
                      color: AppColors.inkSoft,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${controller.films.length} film',
                  style: const TextStyle(
                    color: AppColors.inkSoft,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _tab(int index, String label, IconData icon) {
    final selected = controller.tabIndex.value == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.changeTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primary : null,
            borderRadius: BorderRadius.circular(18),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.purple.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18, color: selected ? Colors.white : AppColors.inkSoft),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.inkSoft,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ body

class _Body extends StatelessWidget {
  final FilmListController controller;

  const _Body({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final Widget content;
      if (controller.isLoading.value && controller.films.isEmpty) {
        content = const LoadingState(key: ValueKey('loading'));
      } else if (controller.errorMessage.value != null) {
        content = RefreshIndicator(
          key: const ValueKey('error'),
          onRefresh: controller.refreshList,
          child: ErrorState(
            message: controller.errorMessage.value!,
            onRetry: controller.loadFirstPage,
          ),
        );
      } else if (controller.films.isEmpty) {
        content = RefreshIndicator(
          key: const ValueKey('empty'),
          onRefresh: controller.refreshList,
          child: _empty(),
        );
      } else {
        content = RefreshIndicator(
          key: const ValueKey('grid'),
          onRefresh: controller.refreshList,
          child: _grid(context),
        );
      }
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: content,
      );
    });
  }

  Widget _empty() {
    final searching = controller.keyword.value.trim().isNotEmpty;
    if (searching) {
      return EmptyState(
        title: 'Film tidak ditemukan',
        message:
            'Tidak ada judul yang cocok dengan "${controller.keyword.value.trim()}".',
      );
    }
    final watched = controller.sudahDitonton;
    return EmptyState(
      title: watched ? 'Belum ada film yang ditonton' : 'Watchlist masih kosong',
      message: watched
          ? 'Tandai film sebagai "Sudah ditonton" lalu beri rating bintang.'
          : 'Tambahkan film yang ingin kamu tonton, lengkap dengan posternya.',
      action: GradientButton(
        label: 'Tambah Film',
        icon: Icons.add_rounded,
        height: 50,
        onPressed: controller.openAddForm,
      ),
    );
  }

  Widget _grid(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1100
        ? 5
        : width >= 800
            ? 4
            : width >= 560
                ? 3
                : 2;

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        // Muat lebih banyak saat hampir mencapai bawah.
        if (n.metrics.extentAfter < 400) controller.loadMore();
        return false;
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 16,
                crossAxisSpacing: 14,
                childAspectRatio: 0.56,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final film = controller.films[i];
                  return _FilmCard(
                    film: film,
                    onTap: () => controller.openDetail(film),
                    onLongPress: () async {
                      if (await showDeleteConfirmDialog(film.judul)) {
                        controller.deleteFilm(film);
                      }
                    },
                  );
                },
                childCount: controller.films.length,
              ),
            ),
          ),
          SliverToBoxAdapter(child: _footer()),
        ],
      ),
    );
  }

  Widget _footer() {
    Widget child;
    if (controller.isLoadingMore.value) {
      child = const SizedBox.square(
        dimension: 28,
        child: CircularProgressIndicator(strokeWidth: 3),
      );
    } else if (controller.hasMore.value) {
      child = TextButton.icon(
        onPressed: controller.loadMore,
        icon: const Icon(Icons.expand_more_rounded),
        label: const Text('Muat lebih banyak'),
      );
    } else {
      child = const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.pets_rounded, size: 16, color: AppColors.inkSoft),
          SizedBox(width: 6),
          Text('Semua film sudah tampil',
              style: TextStyle(color: AppColors.inkSoft)),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      child: Center(child: child),
    );
  }
}

// ------------------------------------------------------------- film card

class _FilmCard extends StatelessWidget {
  final Film film;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _FilmCard({
    required this.film,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'poster-${film.id}',
                          child: PosterImage(film: film, catSize: 54),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: _badge(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      film.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(size: 16),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${film.tahun}  |  ${film.genre}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge() {
    final watched = film.sudahDitonton && film.rating != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: watched
            ? [
                const Icon(Icons.star_rounded, size: 15, color: AppColors.star),
                const SizedBox(width: 2),
                Text('${film.rating}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 12.5)),
              ]
            : const [
                Icon(Icons.bookmark_rounded, size: 15, color: AppColors.pink),
              ],
      ),
    );
  }
}

// ------------------------------------------------------------- add button

class _AddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _AddButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primary,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.45),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Text('Tambah Film',
                    style: AppTheme.display(size: 17, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
