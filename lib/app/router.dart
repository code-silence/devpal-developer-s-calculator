import 'package:go_router/go_router.dart';

import '../features/home/views/home_screen.dart';
import '../features/json_tools/views/json_formatter_screen.dart';
import '../features/encoding/views/base64_screen.dart';
import '../features/encoding/views/url_screen.dart';
import '../features/generators/views/uuid_screen.dart';
import '../features/converters/views/timestamp_screen.dart';
import '../features/converters/views/color_screen.dart';
import '../features/security/views/hash_screen.dart';
import '../features/converters/views/number_base_screen.dart';
import '../features/regex/views/regex_screen.dart';
import '../features/security/views/jwt_screen.dart';
import '../features/generators/views/lorem_ipsum_screen.dart';
import '../features/qr/views/qr_generator_screen.dart';
import '../features/qr/views/qr_scanner_screen.dart';
import '../features/diff/views/diff_checker_screen.dart';
import '../features/snippets/views/snippets_screen.dart';
import '../features/snippets/views/snippet_editor_screen.dart';
import '../features/snippets/views/snippet_viewer_screen.dart';
import '../features/snippets/models/snippet_model.dart';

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

    GoRoute(
      path: '/tools/hash',
      builder: (context, state) => const HashScreen(),
    ),

    GoRoute(
      path: '/tools/number-base',
      builder: (context, state) => const NumberBaseScreen(),
    ),

    GoRoute(
      path: '/tools/regex',
      builder: (context, state) => const RegexScreen(),
    ),
    GoRoute(path: '/tools/jwt', builder: (context, state) => const JwtScreen()),
    GoRoute(
      path: '/tools/lorem-ipsum',
      builder: (context, state) => const LoremIpsumScreen(),
    ),
    GoRoute(
      path: '/tools/qr',
      builder: (context, state) => const QrGeneratorScreen(),
    ),
    GoRoute(
      path: '/tools/qr-scanner',
      builder: (context, state) => const QrScannerScreen(),
    ),
    GoRoute(
      path: '/tools/diff',
      builder: (context, state) => const DiffCheckerScreen(),
    ),
    GoRoute(
      path: '/tools/snippets',
      builder: (context, state) {
        return const SnippetsScreen();
      },
    ),

    GoRoute(
      path: '/tools/snippets/new',
      builder: (context, state) {
        return const SnippetEditorScreen();
      },
    ),

    GoRoute(
      path: '/tools/snippets/edit',
      builder: (context, state) {
        final snippet = state.extra as SnippetModel;

        return SnippetEditorScreen(snippet: snippet);
      },
    ),

    GoRoute(
      path: '/tools/snippets/view',
      builder: (context, state) {
        final snippet = state.extra as SnippetModel;

        return SnippetViewerScreen(snippet: snippet);
      },
    ),
  ],
);
