// ignore_for_file: type=lint, type=warning

part of 'catalog_provider.dart';

@ProviderFor(CatalogNotifier)
final catalogProvider = CatalogNotifierProvider._();

final class CatalogNotifierProvider
    extends $AsyncNotifierProvider<CatalogNotifier, List<Product>> {
  CatalogNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogNotifierHash();

  @$internal
  @override
  CatalogNotifier create() => CatalogNotifier();
}

String _$catalogNotifierHash() => r'812c93cfe1b6d4d528e75c078b944a2702214764';

abstract class _$CatalogNotifier extends $AsyncNotifier<List<Product>> {
  FutureOr<List<Product>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Product>>, List<Product>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Product>>, List<Product>>,
              AsyncValue<List<Product>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
