import 'package:assetvault_m4/app/tags_field.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';
import 'package:assetvault_m4/theme/app_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Localizations(
      locale: const Locale('zh'),
      delegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...FLocalizations.localizationsDelegates,
      ],
      child: FTheme(
        data: AppTheme.of(Brightness.light),
        child: Overlay(
          initialEntries: <OverlayEntry>[
            OverlayEntry(builder: (BuildContext context) => child),
          ],
        ),
      ),
    ),
  ),
);

class _Harness extends StatefulWidget {
  const _Harness({required this.onChanged, this.onSubmit});

  final ValueChanged<List<String>> onChanged;
  final VoidCallback? onSubmit;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  List<String> tags = const <String>[];

  @override
  Widget build(BuildContext context) => TagsField(
    tags: tags,
    onChanged: (List<String> next) {
      setState(() => tags = next);
      widget.onChanged(next);
    },
    label: '标签',
    hint: '输入后按回车或逗号添加',
    onSubmit: widget.onSubmit,
  );
}

void main() {
  testWidgets('输入逗号即添加标签，逗号后的文本留在输入框', (tester) async {
    final changes = <List<String>>[];
    await tester.pumpWidget(_host(_Harness(onChanged: changes.add)));

    await tester.enterText(find.byType(FTextField), '主视觉,');
    await tester.pump();

    expect(changes.last, <String>['主视觉']);
    expect(find.text('主视觉'), findsOneWidget);
  });

  testWidgets('回车添加标签并清空输入框', (tester) async {
    final changes = <List<String>>[];
    await tester.pumpWidget(_host(_Harness(onChanged: changes.add)));

    await tester.enterText(find.byType(FTextField), '横版');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(changes.last, <String>['横版']);
    expect(find.text('横版'), findsOneWidget);
  });

  testWidgets('多个标签可逐个添加，重复标签不重复添加', (tester) async {
    final changes = <List<String>>[];
    await tester.pumpWidget(_host(_Harness(onChanged: changes.add)));

    await tester.enterText(find.byType(FTextField), '主视觉,横版,');
    await tester.pump();
    await tester.enterText(find.byType(FTextField), '主视觉');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(changes.last, <String>['主视觉', '横版']);
  });

  testWidgets('点击 chip 上的删除图标移除单个标签', (tester) async {
    final changes = <List<String>>[];
    await tester.pumpWidget(_host(_Harness(onChanged: changes.add)));

    await tester.enterText(find.byType(FTextField), '主视觉,横版,');
    await tester.pump();
    expect(find.byIcon(FLucideIcons.x), findsNWidgets(2));

    await tester.tap(find.byIcon(FLucideIcons.x).first);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(changes.last, <String>['横版']);
    expect(find.text('主视觉'), findsNothing);
  });

  testWidgets('输入框为空时回车触发提交回调', (tester) async {
    var submitted = 0;
    await tester.pumpWidget(
      _host(_Harness(onChanged: (_) {}, onSubmit: () => submitted++)),
    );

    await tester.enterText(find.byType(FTextField), '');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(submitted, 1);
  });
}
