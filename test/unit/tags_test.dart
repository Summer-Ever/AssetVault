import 'package:assetvault_m4/core/database/database.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/models/query.dart';
import 'package:assetvault_m4/core/repository/asset_repository.dart';
import 'package:flutter_test/flutter_test.dart';

Asset _asset(String path, {String tags = ''}) => Asset(
  id: 0,
  path: path,
  originalName: path.split(r'\').last,
  type: AssetType.image,
  role: AssetRole.material,
  size: 1,
  modifiedAt: 1,
  addedAt: 1,
  tags: tags,
);

void main() {
  group('多标签模型', () {
    test('规范化：去空白、去重、保持顺序', () {
      expect(Asset.normalizeTagList(<String>[' a ', 'b', 'a', '', '  ']), <String>['a', 'b']);
      expect(Asset.normalizeTags(' a , b ,a '), 'a,b');
      expect(_asset(r'C:\x\1.png', tags: 'a, b, a').tagList, <String>['a', 'b']);
      expect(_asset(r'C:\x\1.png').tagList, isEmpty);
    });

    test('追加标签：保留已有标签并去重', () {
      expect(Asset.mergeTags(<String>['a', 'b'], <String>['b', ' c ']), <String>['a', 'b', 'c']);
      expect(Asset.mergeTags(const <String>[], <String>['x', 'x']), <String>['x']);
      expect(Asset.mergeTags(<String>['a'], <String>['', '  ']), <String>['a']);
    });

    test('规范化结果不可变', () {
      final tags = Asset.normalizeTagList(<String>['a']);
      expect(() => tags.add('b'), throwsUnsupportedError);
    });
  });

  group('多标签持久化', () {
    late DatabaseConnection db;
    late AssetRepository assets;

    setUp(() async {
      db = await AppDatabase.open(path: ':memory:', inMemory: true);
      assets = AssetRepository(db);
    });

    tearDown(() async => db.close());

    test('写入多标签并读回', () async {
      await assets.insertAll(<Asset>[_asset(r'C:\x\1.png', tags: '主视觉, 横版')]);
      final asset = await assets.findByPath(r'C:\x\1.png');
      expect(asset!.tagList, <String>['主视觉', '横版']);
    });

    test('批量追加多标签：不覆盖已有标签、不产生重复', () async {
      await assets.insertAll(<Asset>[_asset(r'C:\x\1.png', tags: '主视觉')]);
      final id = (await assets.findByPath(r'C:\x\1.png'))!.id;

      await assets.addTags(ids: <int>[id], tags: '横版, 主视觉, 2026');

      final asset = await assets.findByPath(r'C:\x\1.png');
      expect(asset!.tagList, <String>['主视觉', '横版', '2026']);
    });

    test('更新元数据可整体替换标签集合', () async {
      await assets.insertAll(<Asset>[_asset(r'C:\x\1.png', tags: 'a,b,c')]);
      final id = (await assets.findByPath(r'C:\x\1.png'))!.id;

      await assets.updateMetadata(id: id, alias: null, note: null, tags: 'b, d');

      final asset = await assets.findByPath(r'C:\x\1.png');
      expect(asset!.tagList, <String>['b', 'd']);
    });

    test('按标签搜索命中任一标签', () async {
      await assets.insertAll(<Asset>[
        _asset(r'C:\x\1.png', tags: '主视觉,横版'),
        _asset(r'C:\x\2.png', tags: '备用'),
      ]);

      final hit = await assets.query(const AssetQuery(search: '横版', limit: 10));
      expect(hit.total, 1);
      expect(hit.items.single.originalName, '1.png');
    });
  });
}
