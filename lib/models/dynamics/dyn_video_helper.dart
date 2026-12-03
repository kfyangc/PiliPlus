import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/utils/date_utils.dart';

/// 格式化动态视频的发布时间，优先使用 pubTs，缺失时回退 pubTime。
String formatDynVideoPubDate(DynamicItemModel item) {
  final author = item.modules.moduleAuthor;
  if (author?.pubTs case final pubTs?) {
    return DateFormatUtils.dateFormat(pubTs);
  }
  return author?.pubTime ?? '';
}

/// 格式化「时间  UP主」信息行，两者均非空时以双空格连接。
String formatDynVideoMeta(DynamicItemModel item) {
  final pubDate = formatDynVideoPubDate(item);
  final name = item.modules.moduleAuthor?.name ?? '';
  if (pubDate.isEmpty) {
    return name;
  }
  if (name.isEmpty) {
    return pubDate;
  }
  return '$pubDate  $name';
}

/// 提取动态中的视频信息，兼容视频、合集、番剧、课堂等类型。
DynamicArchiveModel? extractDynVideo(DynamicItemModel item) =>
    switch (item.type) {
      'DYNAMIC_TYPE_AV' => item.modules.moduleDynamic?.major?.archive,
      'DYNAMIC_TYPE_UGC_SEASON' => item.modules.moduleDynamic?.major?.ugcSeason,
      'DYNAMIC_TYPE_PGC' ||
      'DYNAMIC_TYPE_PGC_UNION' => item.modules.moduleDynamic?.major?.pgc,
      'DYNAMIC_TYPE_COURSES_SEASON' =>
        item.modules.moduleDynamic?.major?.courses,
      _ => null,
    };
