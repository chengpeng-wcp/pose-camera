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
}
