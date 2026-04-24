class CapturedPhoto {
  const CapturedPhoto({
    required this.id,
    required this.filePath,
    required this.capturedAt,
    this.poseTitle,
  });

  final String id;
  final String filePath;
  final String? poseTitle;
  final DateTime capturedAt;

  factory CapturedPhoto.fromJson(Map<String, dynamic> json) {
    return CapturedPhoto(
      id: json['id'] as String,
      filePath: json['filePath'] as String,
      poseTitle: json['poseTitle'] as String?,
      capturedAt: DateTime.parse(json['capturedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filePath': filePath,
      'poseTitle': poseTitle,
      'capturedAt': capturedAt.toIso8601String(),
    };
  }
}
