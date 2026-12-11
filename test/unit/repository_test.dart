import 'package:assetvault_m4/core/database/database.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/models/query.dart';
import 'package:assetvault_m4/core/repository/asset_repository.dart';
import 'package:assetvault_m4/core/repository/project_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DatabaseConnection db;
  late ProjectRepository projects;
  late AssetRepository assets;

  setUp(() async {
    db = await AppDatabase.open(path: ':memory:', inMemory: true);
    projects = ProjectRepository(db);
    assets = AssetRepository(db);
  });

  tearDown(() async => db.close());

  test('打开内存库并建表', () async {
    final rows = await db.query("SELECT name FROM sqlite_master WHERE type='table'");
    final names = <String>{for (final row in rows) row['name']! as String};
    expect(names, containsAll(<String>['projects', 'assets', 'meta']));
  });

  test('项目树：创建、层级、后代、移动防环', () async {
    final now = 1;
    final root = await projects.create(name: 'root', now: now);
    final child = await projects.create(name: 'child', parentId: root, now: now);
    final grand = await projects.create(name: 'grand', parentId: child, now: now);

    expect(await projects.depthOf(root), 0);
    expect(await projects.depthOf(child), 1);
    expect(await projects.depthOf(grand), 2);

    final descendants = await projects.descendantIds(root);
    expect(descendants, containsAll(<int>[child, grand]));

    expect(await projects.isSelfOrDescendant(ancestorId: root, candidateId: root), isTrue);
    expect(await projects.isSelfOrDescendant(ancestorId: root, candidateId: grand), isTrue);
    expect(await projects.isSelfOrDescendant(ancestorId: grand, candidateId: root), isFalse);
  });

  test('回收站语义：软删除与还原', () async {
    final now = 1;
    final root = await projects.create(name: 'root', now: now);
    final child = await projects.create(name: 'child', parentId: root, now: now);

    await projects.moveToTrash(id: root, now: now);
    final active = await projects.listActive();
    expect(active, isEmpty);
    final trashed = await projects.listTrashed();
    expect(trashed.map((e) => e.id), containsAll(<int>[root, child]));

    await projects.restore(id: root, now: now);
    expect((await projects.listActive()).length, 1);
  });

  test('资产：插入去重、查询、筛选、排序、分页', () async {
    final now = 1000;
    final projectId = await projects.create(name: 'p', now: now);
    final inserted = await assets.insertAll(<Asset>[
      Asset(
        id: 0,
        projectId: projectId,
        path: r'C:\a\one.png',
        originalName: 'one.png',
        type: AssetType.image,
        role: AssetRole.material,
        size: 300,
        modifiedAt: now,
        addedAt: now,
      ),
      Asset(
        id: 0,
        projectId: projectId,
        path: r'C:\a\two.mp4',
        originalName: 'two.mp4',
        type: AssetType.video,
        role: AssetRole.output,
        size: 100,
        modifiedAt: now,
        addedAt: now + 1,
      ),
      Asset(
        id: 0,
        path: r'C:\a\three.pdf',
        originalName: 'three.pdf',
        type: AssetType.document,
        role: AssetRole.uncategorized,
        size: 200,
        modifiedAt: now,
        addedAt: now + 2,
      ),
    ]);
    expect(inserted, 3);

    // 重复路径被忽略
    final again = await assets.insertAll(<Asset>[
      Asset(
        id: 0,
        path: r'C:\a\one.png',
        originalName: 'one.png',
        type: AssetType.image,
        role: AssetRole.material,
        size: 300,
        modifiedAt: now,
        addedAt: now,
      ),
    ]);
    expect(again, 0);

    final all = await assets.query(const AssetQuery(limit: 10));
    expect(all.total, 3);

    final byType = await assets.query(const AssetQuery(type: AssetType.video, limit: 10));
    expect(byType.items.single.originalName, 'two.mp4');

    final byProject = await assets.query(AssetQuery(projectId: projectId, limit: 10));
    expect(byProject.total, 2);

    final uncategorized = await assets.query(const AssetQuery(smartView: SmartView.uncategorized, limit: 10));
    expect(uncategorized.items.single.originalName, 'three.pdf');

    final bySizeAsc = await assets.query(const AssetQuery(sortField: SortField.size, ascending: true, limit: 10));
    expect(bySizeAsc.items.map((e) => e.size), <int>[100, 200, 300]);

    final page1 = await assets.query(const AssetQuery(limit: 2, offset: 0));
    final page2 = await assets.query(const AssetQuery(limit: 2, offset: 2));
    expect(page1.items.length, 2);
    expect(page2.items.length, 1);
    expect(page1.hasMore, isTrue);

    final search = await assets.query(const AssetQuery(search: 'two', limit: 10));
    expect(search.items.single.originalName, 'two.mp4');
  });

  test('资产：批量改角色 / 归属 / 标签 / 回收站', () async {
    final now = 1;
    final p1 = await projects.create(name: 'p1', now: now);
    final p2 = await projects.create(name: 'p2', now: now);
    await assets.insertAll(<Asset>[
      Asset(
        id: 0,
        projectId: p1,
        path: r'C:\x\1.png',
        originalName: '1.png',
        type: AssetType.image,
        role: AssetRole.material,
        size: 1,
        modifiedAt: now,
        addedAt: now,
      ),
      Asset(
        id: 0,
        projectId: p1,
        path: r'C:\x\2.png',
        originalName: '2.png',
        type: AssetType.image,
        role: AssetRole.material,
        size: 1,
        modifiedAt: now,
        addedAt: now,
      ),
    ]);
    final page = await assets.query(AssetQuery(projectId: p1, limit: 10));
    final ids = <int>[for (final asset in page.items) asset.id];

    await assets.setRole(ids: ids, role: AssetRole.output);
    expect((await assets.query(AssetQuery(projectId: p1, role: AssetRole.output, limit: 10))).total, 2);

    await assets.setProject(ids: ids, projectId: p2);
    expect((await assets.query(AssetQuery(projectId: p1, limit: 10))).total, 0);

    await assets.addTags(ids: ids, tags: 'a, b, a');
    final tagged = await assets.query(AssetQuery(projectId: p2, limit: 10));
    expect(tagged.items.first.tags, 'a,b');

    await assets.moveToTrash(ids: ids, now: now);
    expect(await assets.countTrashed(), 2);
    expect(await assets.countActive(), 0);

    await assets.restore(ids: ids);
    expect(await assets.countActive(), 2);

    await assets.moveToTrash(ids: ids, now: now);
    await assets.deleteForever(ids: ids);
    expect(await assets.countTrashed(), 0);
  });

  test('资产：丢失标记', () async {
    final now = 1;
    await assets.insertAll(<Asset>[
      Asset(
        id: 0,
        path: r'C:\y\gone.png',
        originalName: 'gone.png',
        type: AssetType.image,
        role: AssetRole.material,
        size: 1,
        modifiedAt: now,
        addedAt: now,
      ),
    ]);
    final changed = await assets.markMissingUnderPath(r'C:\y\gone.png');
    expect(changed, 1);
    final asset = await assets.findByPath(r'C:\y\gone.png');
    expect(asset!.isMissing, isTrue);
  });
}
