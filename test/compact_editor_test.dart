import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pazhoy/src/models/quote.dart';
import 'package:pazhoy/src/providers/style_provider.dart';
import 'package:pazhoy/src/widgets/modern_style_editor.dart';
import 'package:pazhoy/src/widgets/quote_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('home_widget'),
          (_) async => null,
        );
  });

  testWidgets('integrated controls preserve edits and fit narrow phones', (
    tester,
  ) async {
    await (FontLoader(
      'UiPreview',
    )..addFont(rootBundle.load('assets/google_fonts/Lato-Regular.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    final provider = StyleProvider();
    await provider.init();
    final previewKey = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          theme: ThemeData(fontFamily: 'UiPreview'),
          home: RepaintBoundary(
            key: previewKey,
            child: Scaffold(
              backgroundColor: const Color(0xFFF3F4F6),
              body: SafeArea(
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(22),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Personalizar tarjeta',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(Icons.check_rounded),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: QuoteCard(
                            quote: Quote(
                              id: 1,
                              text:
                                  'Respira. Este momento también es un nuevo comienzo.',
                              author: 'Paz Hoy',
                            ),
                            isFavorite: false,
                            onToggleFavorite: () {},
                            exportOnly: true,
                          ),
                        ),
                      ),
                    ),
                    const ModernStyleEditor(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Más edición'), findsNothing);
    expect(find.text('Formato'), findsNothing);
    await tester.scrollUntilVisible(
      find.widgetWithText(FilterChip, 'Negrita'),
      150,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('editor-section-0')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.widgetWithText(FilterChip, 'Negrita'));
    await tester.pumpAndSettle();
    expect(provider.style.design.bold, isTrue);
    await tester.tap(find.byTooltip('Deshacer'));
    await tester.pumpAndSettle();
    expect(provider.style.design.bold, isFalse);
    await tester.tap(find.byTooltip('Rehacer'));
    await tester.pumpAndSettle();
    expect(provider.style.design.bold, isTrue);
    for (final size in [const Size(390, 844), const Size(320, 640)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      for (var index = 0; index < 5; index++) {
        await tester.tap(find.byKey(ValueKey('editor-category-$index')));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Category $index at $size',
        );
      }
    }
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editor-category-2')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('4:5'),
      150,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('editor-section-1')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('4:5'));
    await tester.pumpAndSettle();
    expect(provider.style.aspectRatio, QuoteCardAspectRatio.portrait);
    await tester.tap(find.byKey(const ValueKey('editor-category-0')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const PageStorageKey('editor-section-0')),
      const Offset(0, 1800),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await GoogleFonts.pendingFonts();
    });
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          previewKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory('verification').createSync(recursive: true);
      await File(
        'verification/compact-editor-preview.png',
      ).writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
    });
    await tester.pumpWidget(const SizedBox.shrink());
    await provider.flushPendingChanges();
    provider.dispose();
    await tester.binding.setSurfaceSize(null);
  });
}
