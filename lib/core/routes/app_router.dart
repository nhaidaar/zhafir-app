import 'package:go_router/go_router.dart';

GoRouter createAppRouter(List<RouteBase> routes, {bool signedIn = false}) =>
    GoRouter(
      initialLocation: signedIn ? '/profiles' : null,
      initialExtra: signedIn ? true : null,
      routes: routes,
      onException: (context, state, router) => router.go('/'),
    );
