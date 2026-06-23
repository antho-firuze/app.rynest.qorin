// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_page.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(quranPages)
final quranPagesProvider = QuranPagesProvider._();

final class QuranPagesProvider
    extends $NotifierProvider<quranPages, List<Page>> {
  QuranPagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quranPagesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quranPagesHash();

  @$internal
  @override
  quranPages create() => quranPages();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Page> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Page>>(value),
    );
  }
}

String _$quranPagesHash() => r'ede67c2b8bc6d9a6aaed2f0fb832f4104486d8e4';

abstract class _$quranPages extends $Notifier<List<Page>> {
  List<Page> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<List<Page>, List<Page>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Page>, List<Page>>,
              List<Page>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
