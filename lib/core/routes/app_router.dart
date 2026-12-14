import 'package:go_router/go_router.dart';

GoRouter createAppRouter(List<RouteBase> routes) => GoRouter(
  routes: routes,
  onException: (context, state, router) => router.go('/'),
);
