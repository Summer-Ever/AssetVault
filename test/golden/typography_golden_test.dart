import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/theme/app_theme.dart';

import '../support/test_fonts.dart';

const Size _surface = Size(960, 620);
final GlobalKey _boundaryKey = GlobalKey();

/// 字体样张：同一段中英文分别用 display（衬线）与 body（无衬线）字阶渲染，
/// 用于肉眼确认双族系字体真正生效。
class _Specimen extends StatelessWidget {
  const _Specimen();

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    const sample = '资产库 AssetVault 1.1.0';

    Widget line(String label, TextStyle style) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          SizedBox(
            width: 120,
            child: Text(label, style: typography.body.xs.copyWith(color: colors.mutedForeground)),
          ),
          Expanded(
            child: Text(sample, maxLines: 1, overflow: TextOverflow.ellipsis, style: style.copyWith(color: colors.foreground)),
          ),
        ],
      ),
    );

    return ColoredBox(
      color: colors.background,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'display 族系（Source Serif 4 + Noto Serif SC）',
              style: typography.body.sm.copyWith(color: colors.mutedForeground),
            ),
            const SizedBox(height: 12),
            line('display.xl', typography.display.xl),
            line('display.lg', typography.display.lg),
            line('display.md', typography.display.md),
            line('display.sm', typography.display.sm),
            const FDivider(axis: .horizontal),
            const SizedBox(height: 12),
            Text(
              'body 族系（Inter + Noto Sans SC）',
              style: typography.body.sm.copyWith(color: colors.mutedForeground),
            ),
            const SizedBox(height: 12),
            line('body.md', typography.body.md),
            line('body.sm', typography.body.sm),
            line('body.xs', typography.body.xs),
          ],
        ),
      ),
    );
  }
}

void main() {
  setUpAll(loadTestFonts);

  Future<void> pumpSpecimen(WidgetTester tester, Brightness brightness) async {
    tester.view.physicalSize = _surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      RepaintBoundary(
        key: _boundaryKey,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: FTheme(data: AppTheme.of(brightness), child: const _Specimen()),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('字体样张 · 浅色', (tester) async {
    await pumpSpecimen(tester, Brightness.light);
    await expectLater(find.byKey(_boundaryKey), matchesGoldenFile('goldens/typography_specimen_light.png'));
  });

  testWidgets('字体样张 · 深色', (tester) async {
    await pumpSpecimen(tester, Brightness.dark);
    await expectLater(find.byKey(_boundaryKey), matchesGoldenFile('goldens/typography_specimen_dark.png'));
  });
}
