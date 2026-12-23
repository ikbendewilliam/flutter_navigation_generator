import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:flutter_navigation_generator/src/models/route_config.dart';
import 'package:flutter_navigation_generator/src/resolvers/route_resolver.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const _source = '''
import 'package:flutter_navigation_generator_annotations/flutter_navigation_generator_annotations.dart';

@flutterRoute
class UnnamedPage {
  const UnnamedPage();
}

@flutterRoute
class NamedPage {
  @flutterRouteConstructor
  const NamedPage.named();
}

@flutterRoute
class StaticPage {
  const StaticPage();

  @flutterRouteConstructor
  static StaticPage create() => const StaticPage();
}
''';

void main() {
  group('RouteResolver constructorName', () {
    late Directory directory;
    late Map<String, RouteConfig> routes;

    setUpAll(() async {
      // Inside the package, so that the annotations import resolves.
      directory = Directory('.dart_tool').createTempSync('route_resolver_test');
      final file = File(p.join(directory.path, 'routes.dart'))
        ..writeAsStringSync(_source);
      final path = p.normalize(file.absolute.path);
      final session = AnalysisContextCollection(
        includedPaths: [path],
      ).contextFor(path).currentSession;
      final result =
          await session.getResolvedLibrary(path) as ResolvedLibraryResult;
      final library = result.element;
      routes = {
        for (final element in library.classes)
          element.displayName: RouteResolver([library]).resolve(element).single,
      };
    });

    tearDownAll(() => directory.deleteSync(recursive: true));

    test('is empty for an unnamed constructor', () {
      expect(routes['UnnamedPage']!.constructorName, '');
    });

    test('has no class name for a named constructor', () {
      expect(routes['NamedPage']!.constructorName, 'named');
    });

    test('is the method name for a static method', () {
      expect(routes['StaticPage']!.constructorName, 'create');
    });
  });
}
