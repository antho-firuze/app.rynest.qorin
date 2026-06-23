import 'package:qorin/cff/utils/darkmode_utils.dart';
import 'package:qorin/cff/utils/debouncer.dart';
import 'package:qorin/cff/utils/log_utils.dart';
import 'package:qorin/cff/widgets/custom_ink_well.dart';
import 'package:qorin/features/quran/controllers/quran_setting.dart';
import 'package:qorin/features/quran/models/chapter.dart';
import 'package:qorin/features/quran/models/verse.dart';
import 'package:qorin/cff/utils/ui_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:qorin/features/quran/views/widgets/custom_text.dart';
import 'package:qorin/features/quran/views/widgets/verse_no.dart';
import 'package:scroll_to_index/scroll_to_index.dart';

import '../../utils/ui_helper.dart';

final _kLogName = 'VERSE_TILE';
int _lastVerseId = 0;
final _debouncer = Debouncer(delay: const Duration(milliseconds: 500));

class VerseTile extends ConsumerWidget {
  const VerseTile({
    super.key,
    required this.index,
    required this.autoScrollCtrl,
    required this.chapter,
    required this.verse,
    this.onTap,
    this.onChanged,
  });

  final AutoScrollController autoScrollCtrl;
  final int index;
  final Chapter chapter;
  final Verse verse;
  final Function(Chapter chapter, Verse verse)? onTap;
  final Function(int chapterId, int verseId)? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SliverStickyHeader.builder(
      overlapsContent: true,
      builder: (context, state) {
        if (state.isPinned) {
          _debouncer.run(() {
            if (verse.id != _lastVerseId) {
              logX('chapterId: ${chapter.id} - verseId: ${verse.id} - verseNum:${verse.number}', name: _kLogName);
              onChanged?.call(chapter.id, verse.id);
              _lastVerseId = verse.id;
            }
          });
        }
        return GestureDetector(
          onTap: () => onTap?.call(chapter, verse),
          child: AutoScrollTag(
            key: ValueKey(index),
            controller: autoScrollCtrl,
            index: index,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(padding: const EdgeInsets.only(left: 5, top: 5, bottom: 5), child: VerseNo(verse.number)),
            ),
          ),
        );
      },
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Container(
            color: verse.number % 2 == 1 ? const Color(0xFFEBEBE9).whenDark(oBlack) : oWhite.whenDark(oBlack),
            child: CustomInkWell(
              radius: 0,
              onTap: () => onTap?.call(chapter, verse),
              child: ListView(
                primary: false,
                shrinkWrap: true,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Column(
                      spacing: 10,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 50, right: 5, top: 5),
                          child: CustomText(verse.ar, fontSize: ref.watch(quranSettingProvider).arabicFontSize),
                        ),
                        if (ref.watch(quranSettingProvider).showLatin || ref.watch(quranSettingProvider).showTrans)
                          Padding(
                            padding: const EdgeInsets.only(left: 50, right: 5, bottom: 10),
                            child: Column(
                              spacing: 10,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (ref.watch(quranSettingProvider).showLatin) ...[
                                  Text(
                                    verse.tr,
                                  ).size(ref.watch(quranSettingProvider).latinFontSize).family('glyphs').clr(oGold300),
                                ],
                                if (ref.watch(quranSettingProvider).showTrans) ...[
                                  Text(verse.idn)
                                      .size(ref.watch(quranSettingProvider).transFontSize)
                                      .family('glyphs')
                                      .clr(oBlack.whenDark(oWhite)),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          childCount: 1,
        ),
      ),
    );
  }
}
