package com.example.pose_camera_mobile

import com.example.pose_camera_mobile.camera.NativeCameraViewFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory(
                "pose_camera/native_camera_view",
                NativeCameraViewFactory(this, flutterEngine.dartExecutor.binaryMessenger)
            )
    }
}
