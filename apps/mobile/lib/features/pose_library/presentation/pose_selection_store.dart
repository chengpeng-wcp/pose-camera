import 'package:flutter/foundation.dart';

import '../data/pose_library_models.dart';

class PoseSelectionStore {
  static final ValueNotifier<PoseItem?> selectedPose = ValueNotifier<PoseItem?>(
    null,
  );

  static void select(PoseItem pose) {
    selectedPose.value = pose;
  }
}
