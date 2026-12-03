import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/models/dynamics/dyn_video_helper.dart';
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:material_ui/material_ui.dart';

/// 横版视频的纯展示内容，可复用于动态流内嵌卡片。
class DynVideoCardHContent extends StatelessWidget {
  const DynVideoCardHContent({
    super.key,
    required this.item,
    required this.video,
    this.expandTitle = true,
  });

  final DynamicItemModel item;
  final DynamicArchiveModel video;
  final bool expandTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: .start,
      children: [
        if (video.cover case final cover?) ...[
          AspectRatio(
            aspectRatio: Style.aspectRatio,
            child: LayoutBuilder(
              builder: (context, boxConstraints) {
                final maxWidth = boxConstraints.maxWidth;
                final maxHeight = boxConstraints.maxHeight;
                return Stack(
                  clipBehavior: .none,
                  children: [
                    NetworkImgLayer(
                      src: cover,
                      width: maxWidth,
                      height: maxHeight,
                    ),
                    if (video.badge?.text case final badge?)
                      PBadge(
                        text: badge,
                        top: 6.0,
                        right: 6.0,
                        type: switch (badge) {
                          '充电专属' => .error,
                          _ => .primary,
                        },
                      ),
                    if (video.durationText?.isNotEmpty == true)
                      PBadge(
                        text: video.durationText,
                        right: 6.0,
                        bottom: 6.0,
                        type: .gray,
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 10),
        ],
        _content(theme),
      ],
    );
  }

  Widget _content(ThemeData theme) {
    final title = Text(
      video.title ?? '',
      textAlign: .start,
      style: TextStyle(
        fontSize: theme.textTheme.bodyMedium!.fontSize,
        height: 1.42,
        letterSpacing: 0.3,
      ),
      maxLines: 2,
      overflow: .ellipsis,
    );
    final meta = formatDynVideoMeta(item);
    final stat = video.stat;
    return Expanded(
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: expandTitle ? .max : .min,
        children: [
          if (expandTitle) Expanded(child: title) else title,
          if (meta.isNotEmpty)
            Text(
              meta,
              maxLines: 1,
              overflow: .ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1,
                color: theme.colorScheme.outline,
              ),
            ),
          if (stat != null) ...[
            const SizedBox(height: 3),
            Row(
              spacing: 8,
              children: [
                StatWidget(type: .play, value: stat.play),
                StatWidget(type: .danmaku, value: stat.danmu),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
