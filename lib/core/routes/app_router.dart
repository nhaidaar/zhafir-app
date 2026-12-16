import 'package:go_router/go_router.dart';

GoRouter createAppRouter(
  List<RouteBase> routes, {
  bool signedIn = false,
  String? start,
  Object? extra,
}) => GoRouter(
  initialLocation: start ?? (signedIn ? '/profiles' : null),
  initialExtra: extra ?? (signedIn ? true : null),
  routes: routes,
  onException: (context, state, router) => router.go('/'),
);
