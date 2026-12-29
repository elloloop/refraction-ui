/// How both managers choose a provider. Not exported.
library;

import 'types.dart';

/// The order is: the named provider, the router, the default, the first one.
P resolveProvider<P, O>({
  required String kind,
  required Map<String, P> providers,
  required String? requested,
  required String? defaultProvider,
  required RefractionRouterFn<O>? router,
  required O request,
}) {
  final names = providers.keys.toList();
  final registered = 'Registered providers: [${names.join(', ')}]';

  if (requested != null && requested.isNotEmpty) {
    return providers[requested] ??
        (throw StateError(
          '$kind provider "$requested" not found. $registered',
        ));
  }

  if (router != null) {
    final chosen = router(
      request,
      RefractionRouterContext(
        providers: names,
        defaultProvider: defaultProvider ?? (names.isEmpty ? '' : names.first),
      ),
    );
    final provider = providers[chosen];
    if (provider != null) return provider;
  }

  if (defaultProvider != null && defaultProvider.isNotEmpty) {
    return providers[defaultProvider] ??
        (throw StateError(
          'Default $kind provider "$defaultProvider" not registered. '
          '$registered',
        ));
  }

  if (providers.isEmpty) {
    throw StateError(
      'No $kind providers configured. '
      'Call addProvider() to register at least one provider.',
    );
  }

  return providers.values.first;
}
