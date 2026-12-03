import 'dart:io';

import 'package:PiliPlus/common/widgets/image_grid/image_grid_builder.dart';
import 'package:PiliPlus/common/widgets/image_grid/image_grid_view.dart';
import 'package:PiliPlus/common/widgets/selection_text.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/common/widgets/svg/play_icon.dart';
import 'package:PiliPlus/common/widgets/text_more/text_more.dart';
import 'package:PiliPlus/models/dynamics/dyn_video_helper.dart';
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/pages/dynamics/widgets/content_panel.dart';
import 'package:PiliPlus/pages/dynamics/widgets/dyn_video_card_h.dart';
import 'package:PiliPlus/pages/dynamics/widgets/forward_panel.dart';
import 'package:PiliPlus/pages/dynamics/widgets/video_panel.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

DynamicItemModel _item({
  String type = 'DYNAMIC_TYPE_AV',
  bool? visible,
  Map<String, dynamic>? major,
  Map<String, dynamic>? author,
  Map<String, dynamic>? desc,
}) => DynamicItemModel.fromJson({
  'id_str': '1',
  'type': type,
  'visible': visible,
  'modules': {
    'module_author': ?author,
    'module_dynamic': {
      'major': ?major,
      'desc': ?desc,
    },
  },
});

Map<String, dynamic> _author({
  String name = 'UP主',
  int? pubTs,
  String? pubTime,
}) => {
  'mid': 1,
  'name': name,
  'face': '',
  'pub_ts': pubTs,
  'pub_time': pubTime,
};

Map<String, dynamic> _video([
  String title = 'video',
  String? cover = 'https://example.com/cover.jpg',
  Map<String, dynamic>? stat = const {'play': '100', 'danmaku': '10'},
]) => {
  'title': title,
  'bvid': 'BV1xx411c7mD',
  'cover': cover,
  'duration_text': '12:34',
  'stat': stat,
};

Map<String, dynamic> _desc([String text = '正文内容']) => {
  'rich_text_nodes': [
    {'type': 'RICH_TEXT_NODE_TYPE_TEXT', 'orig_text': text},
  ],
};

Map<String, dynamic> _pic({
  int width = 1920,
  int height = 1080,
}) => {
  'width': width,
  'height': height,
  'url': '',
};

Future<void> _pumpVideoSeason(
  WidgetTester tester, {
  required DynamicItemModel item,
  bool isSave = false,
  int floor = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Builder(
            builder: (context) => videoSeasonWidget(
              context,
              floor: floor,
              theme: Theme.of(context),
              item: item,
              isSave: isSave,
              isDetail: false,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpForward(
  WidgetTester tester, {
  required DynamicItemModel item,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Builder(
            builder: (context) => forwardPanel(
              context,
              floor: 2,
              theme: Theme.of(context),
              orig: item,
              isSave: false,
              isDetail: false,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpContent(
  WidgetTester tester, {
  required DynamicItemModel item,
  bool isSave = false,
  bool isDetail = false,
  int floor = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Builder(
            builder: (context) => content(
              context,
              floor: floor,
              theme: Theme.of(context),
              item: item,
              isSave: isSave,
              isDetail: isDetail,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('dyn_compact_mode_test');
    Hive.init(tempDir.path);
    GStorage.regAdapter();
    GStorage.setting = await Hive.openBox('setting');
    GStorage.localCache = await Hive.openBox('localCache');
    // Initialize the singleton outside testWidgets' fake async zone.
    GlobalData().dynCompactMode.value = false;
  });

  tearDownAll(() async {
    try {
      await Hive.close().timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Hive.close failed: $e');
    }
    try {
      await tempDir.delete(recursive: true).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('tempDir.delete failed: $e');
    }
  });

  group('Pref.dynCompactMode', () {
    setUp(() async {
      await GStorage.setting.delete(SettingBoxKey.dynCompactMode);
    });

    test('默认关闭', () {
      expect(Pref.dynCompactMode, isFalse);
    });

    test('持久化读写', () async {
      await GStorage.setting.put(SettingBoxKey.dynCompactMode, true);
      expect(Pref.dynCompactMode, isTrue);

      await GStorage.setting.put(SettingBoxKey.dynCompactMode, false);
      expect(Pref.dynCompactMode, isFalse);
    });
  });

  group('formatDynVideoPubDate / formatDynVideoMeta', () {
    test('优先使用 pubTs', () {
      final pubTs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final item = _item(
        major: {'archive': _video()},
        author: _author(name: 'UP主', pubTs: pubTs, pubTime: '旧时间'),
      );
      expect(formatDynVideoPubDate(item), isNotEmpty);
      expect(formatDynVideoPubDate(item), isNot('旧时间'));
      expect(formatDynVideoMeta(item), endsWith('  UP主'));
    });

    test('pubTs 缺失时回退 pubTime', () {
      final item = _item(
        major: {'archive': _video()},
        author: _author(name: 'UP主', pubTime: '3小时前'),
      );
      expect(formatDynVideoPubDate(item), '3小时前');
      expect(formatDynVideoMeta(item), '3小时前  UP主');
    });

    test('仅作者或仅时间时只返回非空一方', () {
      final onlyName = _item(
        major: {'archive': _video()},
        author: _author(name: 'UP主'),
      );
      expect(formatDynVideoMeta(onlyName), 'UP主');

      final onlyTime = _item(
        major: {'archive': _video()},
        author: _author(name: '', pubTime: '3小时前'),
      );
      expect(formatDynVideoMeta(onlyTime), '3小时前');
    });

    test('作者与时间均缺失时返回空字符串', () {
      final item = _item(major: {'archive': _video()});
      expect(formatDynVideoPubDate(item), '');
      expect(formatDynVideoMeta(item), '');
    });
  });

  group('extractDynVideo', () {
    test('提取视频动态', () {
      final item = _item(major: {'archive': _video()});
      expect(extractDynVideo(item)?.title, 'video');
    });

    test('提取合集动态', () {
      final item = _item(
        type: 'DYNAMIC_TYPE_UGC_SEASON',
        major: {'ugc_season': _video('season')},
      );
      expect(extractDynVideo(item)?.title, 'season');
    });

    test('提取番剧与番剧联合投稿动态', () {
      for (final type in ['DYNAMIC_TYPE_PGC', 'DYNAMIC_TYPE_PGC_UNION']) {
        final item = _item(
          type: type,
          major: {'pgc': _video('pgc')},
        );
        expect(extractDynVideo(item)?.title, 'pgc', reason: type);
      }
    });

    test('提取课堂动态', () {
      final item = _item(
        type: 'DYNAMIC_TYPE_COURSES_SEASON',
        major: {'courses': _video('courses')},
      );
      expect(extractDynVideo(item)?.title, 'courses');
    });

    test('非视频动态返回 null', () {
      final item = _item(
        type: 'DYNAMIC_TYPE_OPUS',
        major: {
          'opus': {'title': 'opus'},
        },
      );
      expect(extractDynVideo(item), isNull);
    });

    test('类型与 major 字段不匹配时返回 null', () {
      final item = _item(
        type: 'DYNAMIC_TYPE_PGC',
        major: {'archive': _video()},
      );
      expect(extractDynVideo(item), isNull);
    });
  });

  group('ImageGrid calcGridInfo', () {
    const constraints = BoxConstraints(maxWidth: 336);
    const unit = (336 - 2 * space) / 3;

    test('单张横幅图默认满宽', () {
      final image = ImageModel(width: 1920, height: 1080, url: '');
      final info = ImageGridRenderObjectElement.calcGridInfo(
        [image],
        constraints,
      );
      expect(info.size.width, 336);
    });

    test('单张横幅图开启紧凑后缩为 2/3 宽且保持比例', () {
      for (final ratio in const [
        (1920, 1080),
        (900, 383),
      ]) {
        final image = ImageModel(
          width: ratio.$1,
          height: ratio.$2,
          url: '',
        );
        final info = ImageGridRenderObjectElement.calcGridInfo(
          [image],
          constraints,
          compactSingleWide: true,
        );
        expect(info.size.width, closeTo(2 * unit, 0.01), reason: '$ratio');
        expect(
          info.size.width / info.size.height,
          closeTo(ratio.$1 / ratio.$2, 0.001),
          reason: '$ratio',
        );
      }
    });

    test('竖图与多图不受 compactSingleWide 影响', () {
      final portrait = ImageModel(width: 1080, height: 1440, url: '');
      final portraitInfo = ImageGridRenderObjectElement.calcGridInfo(
        [portrait],
        constraints,
        compactSingleWide: true,
      );
      final portraitDefault = ImageGridRenderObjectElement.calcGridInfo(
        [portrait],
        constraints,
      );
      expect(portraitInfo.size, portraitDefault.size);

      final multi = [
        ImageModel(width: 1920, height: 1080, url: ''),
        ImageModel(width: 1000, height: 1000, url: ''),
        ImageModel(width: 800, height: 1200, url: ''),
      ];
      final multiInfo = ImageGridRenderObjectElement.calcGridInfo(
        multi,
        constraints,
        compactSingleWide: true,
      );
      final multiDefault = ImageGridRenderObjectElement.calcGridInfo(
        multi,
        constraints,
      );
      expect(multiInfo.size, multiDefault.size);
    });
  });

  group('videoSeasonWidget compact mode', () {
    tearDown(() {
      GlobalData().dynCompactMode.value = false;
    });

    testWidgets('开关即时切换原始与紧凑横版样式', (tester) async {
      final item = _item(
        major: {'archive': _video('视频标题', '')},
        author: _author(name: 'UP主', pubTime: '3小时前'),
      );

      GlobalData().dynCompactMode.value = false;
      await _pumpVideoSeason(tester, item: item);

      expect(find.byType(PlayIcon), findsOneWidget);
      expect(find.byType(DynVideoCardHContent), findsNothing);

      GlobalData().dynCompactMode.value = true;
      await tester.pump();

      expect(find.byType(PlayIcon), findsNothing);
      expect(find.byType(DynVideoCardHContent), findsOneWidget);
      expect(find.byIcon(Icons.more_vert_outlined), findsNothing);
    });

    testWidgets('isSave 时不受开关影响', (tester) async {
      GlobalData().dynCompactMode.value = true;
      final item = _item(
        major: {'archive': _video('视频标题', '')},
        author: _author(pubTime: '3小时前'),
      );

      await _pumpVideoSeason(tester, item: item, isSave: true);
      expect(find.byType(PlayIcon), findsOneWidget);
      expect(find.byType(DynVideoCardHContent), findsNothing);
    });

    testWidgets('转发嵌套视频同步使用紧凑样式', (tester) async {
      GlobalData().dynCompactMode.value = true;
      final item = _item(
        major: {'archive': _video('嵌套视频', '')},
        author: _author(pubTime: '3小时前'),
      );

      await _pumpForward(tester, item: item);

      expect(find.byType(DynVideoCardHContent), findsOneWidget);
      expect(find.byType(PlayIcon), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('无封面与无统计时不产生渲染异常', (tester) async {
      GlobalData().dynCompactMode.value = true;
      final item = _item(
        major: {'archive': _video('无封面', null, null)},
        author: _author(pubTime: '3小时前'),
      );

      await _pumpVideoSeason(tester, item: item);

      expect(find.byType(DynVideoCardHContent), findsOneWidget);
      expect(find.byType(StatWidget), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('content compact mode', () {
    tearDown(() {
      GlobalData().dynCompactMode.value = false;
    });

    testWidgets('正文 maxLines 随开关在 6 与 3 间切换', (tester) async {
      final item = _item(
        type: 'DYNAMIC_TYPE_WORD',
        desc: _desc('很长的动态正文'),
      );

      GlobalData().dynCompactMode.value = false;
      await _pumpContent(tester, item: item);
      expect(tester.widget<TextMore>(find.byType(TextMore)).maxLines, 6);

      GlobalData().dynCompactMode.value = true;
      await tester.pump();
      expect(tester.widget<TextMore>(find.byType(TextMore)).maxLines, 3);
    });

    testWidgets('isSave 时正文完整展示', (tester) async {
      GlobalData().dynCompactMode.value = true;
      final item = _item(
        type: 'DYNAMIC_TYPE_WORD',
        desc: _desc('很长的动态正文'),
      );

      await _pumpContent(tester, item: item, isSave: true);
      expect(tester.widget<TextMore>(find.byType(TextMore)).maxLines, isNull);
    });

    testWidgets('详情页主楼使用 SelectionText 不折叠', (tester) async {
      GlobalData().dynCompactMode.value = true;
      final item = _item(
        type: 'DYNAMIC_TYPE_WORD',
        desc: _desc('很长的动态正文'),
      );

      await _pumpContent(tester, item: item, isDetail: true);
      expect(find.byType(SelectionText), findsOneWidget);
      expect(find.byType(TextMore), findsNothing);
    });

    testWidgets('专栏单图随开关在满宽与 2/3 宽间切换', (tester) async {
      final item = _item(
        type: 'DYNAMIC_TYPE_ARTICLE',
        major: {
          'opus': {
            'pics': [_pic()],
          },
        },
      );

      GlobalData().dynCompactMode.value = false;
      await _pumpContent(tester, item: item);
      expect(
        tester
            .widget<ImageGridView>(find.byType(ImageGridView))
            .compactSingleWide,
        isFalse,
      );

      GlobalData().dynCompactMode.value = true;
      await tester.pump();
      expect(
        tester
            .widget<ImageGridView>(find.byType(ImageGridView))
            .compactSingleWide,
        isTrue,
      );
    });

    testWidgets('普通图文单图随开关在满宽与 2/3 宽间切换，isSave 不受影响', (tester) async {
      final item = _item(
        type: 'DYNAMIC_TYPE_DRAW',
        major: {
          'opus': {
            'pics': [_pic()],
          },
        },
      );

      GlobalData().dynCompactMode.value = false;
      await _pumpContent(tester, item: item);
      expect(
        tester
            .widget<ImageGridView>(find.byType(ImageGridView))
            .compactSingleWide,
        isFalse,
      );

      GlobalData().dynCompactMode.value = true;
      await tester.pump();
      expect(
        tester
            .widget<ImageGridView>(find.byType(ImageGridView))
            .compactSingleWide,
        isTrue,
      );

      await _pumpContent(tester, item: item, isSave: true);
      expect(
        tester
            .widget<ImageGridView>(find.byType(ImageGridView))
            .compactSingleWide,
        isFalse,
      );
    });

    testWidgets('富文本内联单图随开关切换 2/3 宽（如转发附带单图）', (tester) async {
      final item = _item(
        type: 'DYNAMIC_TYPE_FORWARD',
        desc: {
          'rich_text_nodes': [
            {'type': 'RICH_TEXT_NODE_TYPE_TEXT', 'orig_text': '转发附带单图'},
            {
              'type': 'RICH_TEXT_NODE_TYPE_VIEW_PICTURE',
              'pics': [
                {'src': '', 'width': 1920, 'height': 1080},
              ],
            },
          ],
        },
      );

      GlobalData().dynCompactMode.value = false;
      await _pumpContent(tester, item: item);
      expect(
        tester
            .widget<ImageGridView>(find.byType(ImageGridView))
            .compactSingleWide,
        isFalse,
      );

      GlobalData().dynCompactMode.value = true;
      await tester.pump();
      expect(
        tester
            .widget<ImageGridView>(find.byType(ImageGridView))
            .compactSingleWide,
        isTrue,
      );
    });
  });
}
