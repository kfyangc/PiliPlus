// 视频or合集
import 'dart:math';

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/svg/play_icon.dart';
import 'package:PiliPlus/models/common/badge_type.dart';
import 'package:PiliPlus/models/dynamics/dyn_video_helper.dart';
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/pages/dynamics/widgets/dyn_video_card_h.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

Widget videoSeasonWidget(
  BuildContext context, {
  required int floor,
  required ThemeData theme,
  required DynamicItemModel item,
  required bool isSave,
  required bool isDetail,
}) {
  // type archive  ugcSeason
  // archive 视频/显示发布人
  // ugcSeason 合集/不显示发布人
  final video = extractDynVideo(item);
  if (video == null) {
    return const SizedBox.shrink();
  }

  final EdgeInsets padding = floor == 1
      ? const EdgeInsets.symmetric(horizontal: 12)
      : EdgeInsets.zero;

  final original = _originalVideoWidget(
    theme: theme,
    video: video,
    padding: padding,
    isDetail: isDetail,
  );

  if (isSave) {
    return original;
  }

  return Obx(() {
    if (!GlobalData().dynCompactMode.value) {
      return original;
    }
    return _compactVideoWidget(
      item: item,
      video: video,
      padding: padding,
    );
  });
}

Widget _originalVideoWidget({
  required ThemeData theme,
  required DynamicArchiveModel video,
  required EdgeInsets padding,
  required bool isDetail,
}) {
  return Padding(
    padding: padding,
    child: Column(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (video.cover case final cover?)
          Stack(
            clipBehavior: Clip.none,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => NetworkImgLayer(
                  width: constraints.maxWidth,
                  height: constraints.maxWidth / Style.aspectRatio,
                  src: cover,
                  quality: 40,
                ),
              ),
              if (video.badge?.text case final badge?)
                PBadge(
                  text: badge,
                  top: 8.0,
                  right: 10.0,
                  bottom: null,
                  left: null,
                  type: switch (badge) {
                    '充电专属' => PBadgeType.error,
                    _ => PBadgeType.primary,
                  },
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 70,
                  alignment: Alignment.bottomLeft,
                  padding: const EdgeInsets.fromLTRB(10, 0, 8, 8),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black54,
                      ],
                    ),
                    borderRadius: .vertical(bottom: Style.imgRadius),
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: theme.textTheme.labelMedium!.fontSize,
                      color: Colors.white,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (video.durationText case final durationText?) ...[
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              color: Colors.black45,
                              borderRadius: .all(.circular(4)),
                            ),
                            child: Text(' $durationText '),
                          ),
                          const SizedBox(width: 6),
                        ],
                        if (video.stat case final stat?) ...[
                          Text('${NumUtils.numFormat(stat.play)}播放'),
                          const SizedBox(width: 6),
                          Text('${NumUtils.numFormat(stat.danmu)}弹幕'),
                        ],
                        const Spacer(),
                        const PlayIcon(size: 50),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        if (video.title case final title?)
          Text(
            title,
            maxLines: isDetail ? null : 1,
            style: const TextStyle(fontWeight: FontWeight.bold),
            overflow: isDetail ? null : TextOverflow.ellipsis,
          ),
      ],
    ),
  );
}

Widget _compactVideoWidget({
  required DynamicItemModel item,
  required DynamicArchiveModel video,
  required EdgeInsets padding,
}) {
  final Widget child;
  if (video.cover == null) {
    child = DynVideoCardHContent(
      item: item,
      video: video,
      expandTitle: false,
    );
  } else {
    child = LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = min(
          100.0,
          (constraints.maxWidth * 0.48) / Style.aspectRatio,
        );
        return SizedBox(
          height: cardHeight,
          child: DynVideoCardHContent(item: item, video: video),
        );
      },
    );
  }
  return Padding(padding: padding, child: child);
}
