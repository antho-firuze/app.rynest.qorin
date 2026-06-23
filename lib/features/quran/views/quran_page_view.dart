import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart';
import 'package:qorin/cff/services/snackbar_service.dart';
import 'package:qorin/cff/utils/darkmode_utils.dart';
import 'package:qorin/cff/utils/my_ui.dart';
import 'package:qorin/cff/utils/orientation_utils.dart';
import 'package:qorin/cff/utils/ui_helper.dart';
import 'package:qorin/features/quran/controllers/quran_chapter.dart';
import 'package:qorin/features/quran/controllers/quran_page.dart';
import 'package:qorin/features/quran/controllers/quran_selection.dart';
import 'package:qorin/features/quran/controllers/quran_verse.dart';
import 'package:qorin/features/quran/models/bookmark.dart';
import 'package:qorin/features/quran/models/page.dart';
import 'package:qorin/features/quran/utils/quran_assets_layout2.dart';
import 'package:qorin/features/quran/views/widgets/download_asset_widget.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class QuranPageView extends ConsumerStatefulWidget {
  const QuranPageView({super.key});

  @override
  ConsumerState<QuranPageView> createState() => _QuranPageViewState();
}

class _QuranPageViewState extends ConsumerState<QuranPageView> {
  PageController _pageController = PageController();
  Bookmark? selected;
  bool triggerScrollAfterAssetsDownloaded = false;

  @override
  void initState() {
    selected = ref.read(quranSelectionProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(quranAssetsLayout2Provider.notifier).initialize();
      autoScroll();
    });
    WakelockPlus.enable();
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void autoScroll() {
    if (_pageController.hasClients) {
      print('autoScroll');
      _pageController.jumpToPage((selected?.page ?? 1) - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(quranAssetsLayout2Provider) == false) {
      triggerScrollAfterAssetsDownloaded = true;
      return DownloadAssetWidget(
        progress: ref.watch(quranAssetsLayout2Provider.notifier).progressPercentage,
        title: ref.watch(quranAssetsLayout2Provider.notifier).progressName,
      );
    }

    if (triggerScrollAfterAssetsDownloaded) {
      Future.delayed(Duration.zero, () => autoScroll());
    }

    final pages = ref.watch(quranPagesProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        debugPrint('onPopInvoked');
        WakelockPlus.disable();
        context.pop();

        // if (ref.watch(quranOverlayProvider)) {
        //   ref.read(quranOverlayProvider.notifier).toggle();
        // } else {
        //   WakelockPlus.disable();
        //   context.pop();
        // }
      },
      child: MyUI(
        child: Scaffold(
          backgroundColor: Color(0xFFF5E6C8).whenDark(Colors.black),
          // backgroundColor: const Color(0x9CFFE082),
          body: OrientationBuilder(
            builder: (context, orientation) {
              return PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                reverse: true,
                onPageChanged: (value) async {
                  int page = value + 1;
                  print('onPageChanged: $page');
                  await ref.read(quranSelectionProvider.notifier).lastOpenPage(page);
                },
                itemBuilder: (context, index) {
                  int currentPage = index + 1;
                  final page = pages[index];
                  print('isRightPage: ${page.isRightPage}');

                  final chapterName = ref.read(quranChapterProvider.notifier).getChapterName(page.endChapterId);
                  final juzId = ref.read(quranVerseProvider.notifier).getJuzId(page.startChapterId, page.startVerseNo);
                  final printHizb = ref.read(quranPagesProvider.notifier).getHizbText(index);
                  final printJuz = ref.read(quranPagesProvider.notifier).getJuzText(index);
                  if (printJuz.isNotEmpty) {
                    Future.delayed(
                      Duration.zero,
                      () => SnackBarService(message: Center(child: Text(printJuz).tsTitle().bold())).shown(width: 200),
                    );
                  } else {
                    if (printHizb.isNotEmpty) {
                      Future.delayed(
                        Duration.zero,
                        () =>
                            SnackBarService(message: Center(child: Text(printHizb).tsTitle().bold())).shown(width: 200),
                      );
                    }
                  }
                  if (orientation == Orientation.landscape) {
                    return Stack(
                      children: [
                        ListView(
                          children: [
                            SimplePageInfo(chapterName: chapterName, juz: juzId, hizb: printHizb),
                            QuranPage(pageNo: currentPage, isRightPage: page.isRightPage),
                            Center(child: PageNumber(pageNo: currentPage)),
                          ],
                        ),
                        // INNER GUT
                        Positioned(
                          left: page.isRightPage ? 0 : null,
                          right: page.isRightPage ? null : 0,
                          child: Container(
                            height: context.screenHeight,
                            width: 1,
                            decoration: BoxDecoration(color: Colors.brown.whenDark(Colors.white)),
                          ),
                        ),
                        // OUTER GUT
                        Positioned(
                          left: page.isRightPage ? null : 0,
                          right: page.isRightPage ? 0 : null,
                          child: Container(
                            height: context.screenHeight,
                            width: 10,
                            decoration: BoxDecoration(color: Colors.brown.whenDark(Colors.white)),
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Stack(
                      children: [
                        Center(
                          child: QuranPage(pageNo: currentPage, isRightPage: page.isRightPage),
                        ),
                        SimplePageInfo(chapterName: chapterName, juz: juzId, hizb: printHizb),
                        // INNER GUT
                        Positioned(
                          left: page.isRightPage ? 0 : null,
                          right: page.isRightPage ? null : 0,
                          child: Container(
                            height: context.screenHeight,
                            width: 1,
                            decoration: BoxDecoration(color: Colors.brown.whenDark(Colors.white)),
                          ),
                        ),
                        // OUTER GUT
                        Positioned(
                          left: page.isRightPage ? null : 0,
                          right: page.isRightPage ? 0 : null,
                          child: Container(
                            height: context.screenHeight,
                            width: 10,
                            decoration: BoxDecoration(color: Colors.brown.whenDark(Colors.white)),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: (context.screenWidth / 2) - (currentPage.toString().length * 4),
                          child: PageNumber(pageNo: currentPage),
                        ),
                      ],
                    );
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class QuranPage extends ConsumerStatefulWidget {
  const QuranPage({super.key, required this.pageNo, required this.isRightPage});

  final int pageNo;
  final bool isRightPage;

  @override
  ConsumerState<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends ConsumerState<QuranPage> {
  SelectionState _selectionState = SelectionState();
  Offset? _selectionStart;
  Offset? _selectionEnd;
  bool _isSelecting = false;
  final GlobalKey _imageKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          key: _imageKey,
          onLongPressStart: _onLongPressStart,
          onLongPressMoveUpdate: _onLongPressMoveUpdate,
          onLongPressEnd: _onLongPressEnd,
          onTap: _clearSelection,
          child: InvertColor(
            isInvert: context.isDarkMode,
            child: Image.file(
              File(join(ref.read(quranAssetsLayout2Provider.notifier).appPath, 'pages', '${widget.pageNo}.png')),
              fit: BoxFit.contain,
            ),
          ),
        ),

        // Overlay untuk highlight seleksi
        if (_selectionState.selectedAreas.isNotEmpty) SelectionOverlay(selectedAreas: _selectionState.selectedAreas),

        // Toolbar yang muncul saat ada seleksi
        if (_selectionState.toolbarPosition != null)
          Positioned(
            left: _selectionState.toolbarPosition!.dx,
            top: _selectionState.toolbarPosition!.dy,
            child: SelectionToolbar(
              onBookmark: () => _handleAction('bookmark'),
              onTag: () => _handleAction('tag'),
              onShare: () => _handleAction('share'),
              onTranslate: () => _handleAction('translate'),
              onPlay: () => _handleAction('play'),
              onClose: _clearSelection,
            ),
          ),
      ],
    );
  }

  void _onLongPressStart(LongPressStartDetails details) {
    setState(() {
      _isSelecting = true;
      _selectionStart = details.localPosition;
      _selectionEnd = details.localPosition;
      _selectionState = SelectionState();

      print('_onLongPressStart_selectionStart: $_selectionStart');
      print('_onLongPressStart_selectionEnd: $_selectionEnd');
    });
  }

  void _onLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (!_isSelecting) return;

    setState(() {
      _selectionEnd = details.localPosition;

      // Buat rect dari start ke end
      final rect = Rect.fromPoints(_selectionStart!, _selectionEnd!);

      _selectionState = SelectionState(selectedAreas: [SelectionArea(rect: rect)]);

      print('_onLongPressMoveUpdate_selectionEnd: $_selectionEnd');
      print('_onLongPressMoveUpdate_selectionState: ${_selectionState.selectedAreas}');
    });
  }

  void _onLongPressEnd(LongPressEndDetails details) {
    if (!_isSelecting) return;

    // print('_onLongPressEnd_selectionEnd: $_selectionEnd');
    setState(() {
      _isSelecting = false;
      if (_selectionState.selectedAreas.isEmpty) return;

      print('_onLongPressEnd_selectionState: ${_selectionState.selectedAreas.first.rect}');

      // Hitung posisi toolbar (di atas seleksi)
      final rect = _selectionState.selectedAreas.first.rect;
      final toolbarY = rect.top - 60; // 60px di atas seleksi

      _selectionState = _selectionState.copyWith(
        toolbarPosition: Offset(
          rect.center.dx - 100, // Center toolbar
          toolbarY.clamp(0.0, double.infinity),
        ),
      );
    });
  }

  void _clearSelection() {
    print('ontap');
    setState(() {
      _selectionState = SelectionState();
      _selectionStart = null;
      _selectionEnd = null;
      _isSelecting = false;
    });
  }

  void _handleAction(String action) {
    // Handle actions
    switch (action) {
      case 'bookmark':
        _showSnackBar('Bookmark ditambahkan');
        break;
      case 'tag':
        _showSnackBar('Tag ditambahkan');
        break;
      case 'share':
        _showSnackBar('Membagikan ayat...');
        break;
      case 'translate':
        _showSnackBar('Menampilkan terjemahan...');
        break;
      case 'play':
        _showSnackBar('Memutar audio...');
        break;
    }
    _clearSelection();
  }

  void _showSnackBar(String message) {
    SnackBarService(message: Center(child: Text(message).tsTitle().bold())).shown();
    // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
  }
}

class InvertColor extends StatelessWidget {
  const InvertColor({super.key, required this.child, required this.isInvert});

  final Widget child;
  final bool isInvert;

  @override
  Widget build(BuildContext context) {
    if (!isInvert) return child;
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        -1, //RED
        0,
        0,
        0,
        255, //GREEN
        0,
        -1,
        0,
        0,
        255, //BLUE
        0,
        0,
        -1,
        0,
        255, //ALPHA
        0,
        0,
        0,
        1,
        0,
      ]),
      child: child,
    );
  }
}

class SimplePageInfo extends StatelessWidget {
  const SimplePageInfo({super.key, required this.chapterName, required this.juz, required this.hizb});

  final String chapterName;
  final int juz;
  final String hizb;

  @override
  Widget build(BuildContext context) {
    var _hizb = hizb.isEmpty ? '' : ', $hizb';
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.isLandscape ? 60.0 : 30.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          context.isLandscape
              ? Text('Surah $chapterName').tsHeadline().bold()
              : Text('Surah $chapterName').tsTitle().bold(),
          context.isLandscape
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Text("Juz' $juz").tsHeadline().bold(), Text(_hizb).tsHeadline().bold()],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Text("Juz' $juz").tsTitle().bold(), Text(_hizb).tsTitle().bold()],
                ),
        ],
      ),
    );
  }
}

class PageNumber extends ConsumerWidget {
  const PageNumber({super.key, required this.pageNo});

  final int pageNo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return context.isLandscape ? Text('$pageNo').tsHeadline() : Text('$pageNo').tsTitle();
  }
}

class SelectionArea {
  final Rect rect;
  final String? text;
  final int? ayahNumber;

  SelectionArea({required this.rect, this.text, this.ayahNumber});
}

class SelectionState {
  final List<SelectionArea> selectedAreas;
  final Offset? toolbarPosition;

  SelectionState({this.selectedAreas = const [], this.toolbarPosition});

  SelectionState copyWith({List<SelectionArea>? selectedAreas, Offset? toolbarPosition}) {
    return SelectionState(
      selectedAreas: selectedAreas ?? this.selectedAreas,
      toolbarPosition: toolbarPosition ?? this.toolbarPosition,
    );
  }
}

class SelectionOverlay extends StatelessWidget {
  final List<SelectionArea> selectedAreas;

  const SelectionOverlay({Key? key, required this.selectedAreas}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: SelectionPainter(selectedAreas: selectedAreas),
        size: Size.infinite,
      ),
    );
  }
}

class SelectionPainter extends CustomPainter {
  final List<SelectionArea> selectedAreas;

  SelectionPainter({required this.selectedAreas});

  @override
  void paint(Canvas canvas, Size size) {
    for (final area in selectedAreas) {
      // Draw highlight rectangle
      final paint = Paint()
        ..color = const Color(0xFF4CAF50)
            .withValues(alpha: 0.3) // Hijau transparan
        ..style = PaintingStyle.fill;

      canvas.drawRect(area.rect, paint);

      // Draw border
      final borderPaint = Paint()
        ..color = const Color(0xFF4CAF50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      canvas.drawRect(area.rect, borderPaint);
    }
  }

  @override
  bool shouldRepaint(SelectionPainter oldDelegate) {
    return oldDelegate.selectedAreas != selectedAreas;
  }
}

class SelectionToolbar extends StatelessWidget {
  final VoidCallback onBookmark;
  final VoidCallback onTag;
  final VoidCallback onShare;
  final VoidCallback onTranslate;
  final VoidCallback onPlay;
  final VoidCallback onClose;

  const SelectionToolbar({
    Key? key,
    required this.onBookmark,
    required this.onTag,
    required this.onShare,
    required this.onTranslate,
    required this.onPlay,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF2E7D32), // Hijau tua
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToolbarButton(icon: Icons.bookmark_border, onPressed: onBookmark),
          const SizedBox(width: 4),
          _ToolbarButton(icon: Icons.label_outline, onPressed: onTag),
          const SizedBox(width: 4),
          _ToolbarButton(icon: Icons.share, onPressed: onShare),
          const SizedBox(width: 4),
          _ToolbarButton(icon: Icons.language, onPressed: onTranslate),
          const SizedBox(width: 4),
          _ToolbarButton(icon: Icons.play_arrow, onPressed: onPlay),
          const SizedBox(width: 8),
          InkWell(
            onTap: onClose,
            child: const Icon(Icons.close, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _ToolbarButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
