import 'package:go_router/go_router.dart';

import '../features/home/views/home_screen.dart';
import '../features/json_tools/views/json_formatter_screen.dart';
import '../features/encoding/views/base64_screen.dart';
import '../features/encoding/views/url_screen.dart';
import '../features/generators/views/uuid_screen.dart';
import '../features/converters/views/timestamp_screen.dart';
import '../features/converters/views/color_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),

    GoRoute(
      path: '/tools/json',
      builder: (context, state) => const JsonFormatterScreen(),
    ),
    GoRoute(
      path: '/tools/base64',
      builder: (context, state) => const Base64Screen(),
    ),
    GoRoute(path: '/tools/url', builder: (context, state) => const UrlScreen()),

    GoRoute(
      path: '/tools/uuid',
      builder: (context, state) => const UuidScreen(),
    ),

    GoRoute(
      path: '/tools/timestamp',
      builder: (context, state) => const TimestampScreen(),
    ),

    GoRoute(
      path: '/tools/color',
      builder: (context, state) => const ColorScreen(),
    ),
  ],
);
