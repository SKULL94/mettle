import '../../domain/entities/share_link.dart';

abstract final class ShareLinkModel {
  static ShareLink fromJson(Map<String, dynamic> json) {
    return ShareLink(
      shareId: json['share_id'] as String? ?? '',
      url: json['url'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      caption: json['caption'] as String? ?? '',
      shareText: json['share_text'] as String? ?? '',
    );
  }
}
