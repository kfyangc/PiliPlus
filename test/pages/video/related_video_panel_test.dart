import 'package:PiliPlus/pages/video/related/controller.dart';
import 'package:PiliPlus/pages/video/related/view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const heroTag = 'related_single_column_test';

  tearDown(() {
    if (Get.isRegistered<RelatedController>(tag: heroTag)) {
      Get.delete<RelatedController>(tag: heroTag);
    }
    Get.routing.args = null;
  });

  testWidgets('视频详情相关视频栏在宽屏下始终保持单栏', (tester) async {
    Get.routing.args = {'bvid': 'BV1xx411c7mD'};
    Get.put(RelatedController(autoQuery: false), tag: heroTag);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: CustomScrollView(
              slivers: [
                RelatedVideoPanel(heroTag: heroTag),
              ],
            ),
          ),
        ),
      ),
    );

    final grid = tester.widget<SliverGrid>(find.byType(SliverGrid));
    final delegate = grid.gridDelegate;
    expect(delegate, isA<SliverGridDelegateWithFixedCrossAxisCount>());
    expect(
      (delegate as SliverGridDelegateWithFixedCrossAxisCount).crossAxisCount,
      1,
    );
  });
}
