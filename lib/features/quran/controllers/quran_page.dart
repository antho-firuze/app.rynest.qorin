import 'package:qorin/cff/utils/log_utils.dart';
import 'package:qorin/features/quran/models/page.dart';
import 'package:qorin/features/quran/utils/db_quran_helper.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'quran_page.g.dart';

final _kLogName = 'QURAN-VERSE';

@Riverpod(keepAlive: true)
class quranPages extends _$quranPages {
  @override
  List<Page> build() => [];

  Future initialize() async => state = await _fetchPages();

  Future<List<Page>> _fetchPages() async {
    final data = await DBQuranHelper.instance.getPages();
    if (data.isEmpty) return [];
    final result = data.map((e) => Page.fromJson(e)).toList();

    logD('fetch Pages: ${result.length}', name: _kLogName);

    return result;
  }

  String getHizbText(int index) {
    return index == 0
        ? ''
        : state[index - 1].hizbText == state[index].hizbText
        ? ''
        : state[index].hizbText;
  }

  String getJuzText(int index) {
    return index == 0
        ? ''
        : state[index - 1].juz == state[index].juz
        ? ''
        : 'Juz ${state[index].juz}';
  }

  int getChapterId(int pageId) => state.firstWhere((page) => page.id == pageId).startChapterId;

  int getVerseNo(int pageId) => state.firstWhere((page) => page.id == pageId).startVerseNo;
}
