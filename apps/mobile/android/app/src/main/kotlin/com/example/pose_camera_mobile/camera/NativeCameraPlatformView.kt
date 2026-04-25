package com.example.pose_camera_mobile.camera

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.util.Size
import android.view.View
import androidx.camera.core.Camera
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min

class NativeCameraPlatformView(
    private val context: Context,
    messenger: BinaryMessenger,
    viewId: Int
) : PlatformView, MethodChannel.MethodCallHandler {
    private val previewView = PreviewView(context)
    private val channel = MethodChannel(messenger, "pose_camera/native_camera_$viewId")
    private val cameraExecutor: ExecutorService = Executors.newSingleThreadExecutor()

    private var cameraProvider: ProcessCameraProvider? = null
    private var camera: Camera? = null
    private var imageCapture: ImageCapture? = null
    private var imageAnalysis: ImageAnalysis? = null
    private var lensFacing = CameraSelector.LENS_FACING_BACK
    private var flashMode = "off"
    private var poseAssistEnabled = true

    init {
        previewView.scaleType = PreviewView.ScaleType.FILL_CENTER
        channel.setMethodCallHandler(this)
    }

    override fun getView(): View = previewView

    override fun dispose() {
        channel.setMethodCallHandler(null)
        cameraProvider?.unbindAll()
        cameraExecutor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> initialize(result)
            "takePicture" -> takePicture(result)
            "switchCamera" -> switchCamera(result)
            "setFlashMode" -> {
                flashMode = call.argument<String>("mode") ?: "off"
                applyFlashMode()
                result.success(cameraState())
                emitState()
            }
            "setZoomLevel" -> {
                val zoom = call.argument<Double>("zoom") ?: 1.0
                setZoomLevel(zoom, result)
            }
            "setPoseAssistEnabled" -> {
                poseAssistEnabled = call.argument<Boolean>("enabled") ?: true
                result.success(null)
            }
            "dispose" -> {
                dispose()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun initialize(result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            result.success(cameraState(permissionDenied = true))
            return
        }

        val providerFuture = ProcessCameraProvider.getInstance(context)
        providerFuture.addListener(
            {
                cameraProvider = providerFuture.get()
                bindCameraUseCases()
                result.success(cameraState())
                emitState()
            },
            ContextCompat.getMainExecutor(context)
        )
    }

    private fun bindCameraUseCases() {
        val lifecycleOwner = context as? LifecycleOwner ?: return
        val provider = cameraProvider ?: return
        val selector = CameraSelector.Builder()
            .requireLensFacing(lensFacing)
            .build()

        val preview = Preview.Builder()
            .build()
            .also { it.setSurfaceProvider(previewView.surfaceProvider) }

        imageCapture = ImageCapture.Builder()
            .setCaptureMode(ImageCapture.CAPTURE_MODE_MAXIMIZE_QUALITY)
            .setJpegQuality(100)
            .build()

        imageAnalysis = ImageAnalysis.Builder()
            .setTargetResolution(Size(640, 480))
            .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
            .build()
            .also { analysis ->
                analysis.setAnalyzer(cameraExecutor) { imageProxy ->
                    // Low-resolution sidecar stream reserved for pose detection.
                    // Closing immediately keeps it from competing with photo capture.
                    imageProxy.close()
                }
            }

        provider.unbindAll()
        camera = provider.bindToLifecycle(
            lifecycleOwner,
            selector,
            preview,
            imageCapture,
            imageAnalysis
        )
        applyFlashMode()
    }

    private fun takePicture(result: MethodChannel.Result) {
        val capture = imageCapture
        if (capture == null) {
            result.error("camera_not_ready", "Camera is not ready", null)
            return
        }

        val file = File(
            context.filesDir,
            "pose_duck_${System.currentTimeMillis()}.jpg"
        )
        val metadata = ImageCapture.Metadata().apply {
            isReversedHorizontal = lensFacing == CameraSelector.LENS_FACING_FRONT
        }
        val outputOptions = ImageCapture.OutputFileOptions.Builder(file)
            .setMetadata(metadata)
            .build()

        capture.takePicture(
            outputOptions,
            ContextCompat.getMainExecutor(context),
            object : ImageCapture.OnImageSavedCallback {
                override fun onImageSaved(outputFileResults: ImageCapture.OutputFileResults) {
                    result.success(file.absolutePath)
                }

                override fun onError(exception: ImageCaptureException) {
                    result.error("capture_failed", exception.message, null)
                }
            }
        )
    }

    private fun switchCamera(result: MethodChannel.Result) {
        lensFacing = if (lensFacing == CameraSelector.LENS_FACING_BACK) {
            CameraSelector.LENS_FACING_FRONT
        } else {
            CameraSelector.LENS_FACING_BACK
        }
        bindCameraUseCases()
        result.success(cameraState())
        emitState()
    }

    private fun setZoomLevel(zoom: Double, result: MethodChannel.Result) {
        val currentCamera = camera
        val zoomState = currentCamera?.cameraInfo?.zoomState?.value
        if (currentCamera == null || zoomState == null) {
            result.success(cameraState())
            return
        }

        val target = zoom
            .coerceAtLeast(zoomState.minZoomRatio.toDouble())
            .coerceAtMost(zoomState.maxZoomRatio.toDouble())
            .toFloat()

        currentCamera.cameraControl.setZoomRatio(target)
        result.success(cameraState(currentZoomOverride = target.toDouble()))
        emitState()
    }

    private fun applyFlashMode() {
        val capture = imageCapture ?: return
        val currentCamera = camera ?: return

        currentCamera.cameraControl.enableTorch(flashMode == "torch")
        capture.flashMode = when (flashMode) {
            "auto" -> ImageCapture.FLASH_MODE_AUTO
            "on" -> ImageCapture.FLASH_MODE_ON
            else -> ImageCapture.FLASH_MODE_OFF
        }
    }

    private fun cameraState(
        permissionDenied: Boolean = false,
        currentZoomOverride: Double? = null
    ): Map<String, Any> {
        val zoomState = camera?.cameraInfo?.zoomState?.value
        val minZoom = zoomState?.minZoomRatio?.toDouble() ?: 1.0
        val maxZoom = min(zoomState?.maxZoomRatio?.toDouble() ?: 1.0, 10.0)
        val currentZoom = currentZoomOverride ?: zoomState?.zoomRatio?.toDouble() ?: 1.0
        val presets = listOf(minZoom, 1.0, 2.0, 3.0, 5.0, maxZoom)
            .filter { it >= minZoom && it <= maxZoom }
            .fold(mutableListOf<Double>()) { result, value ->
                if (result.none { abs(it - value) < 0.05 }) {
                    result.add(value)
                }
                result
            }
            .sorted()

        return mapOf(
            "isInitialized" to (camera != null),
            "permissionDenied" to permissionDenied,
            "isFrontCamera" to (lensFacing == CameraSelector.LENS_FACING_FRONT),
            "minZoom" to max(0.1, minZoom),
            "maxZoom" to maxZoom,
            "currentZoom" to currentZoom,
            "flashMode" to flashMode,
            "poseAssistEnabled" to poseAssistEnabled,
            "zoomPresets" to presets
        )
    }

    private fun emitState() {
        channel.invokeMethod("stateChanged", cameraState())
    }
}
