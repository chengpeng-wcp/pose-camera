import AVFoundation
import Flutter
import UIKit

final class NativeCameraPlugin: NSObject {
  static func register(with registry: FlutterPluginRegistry) {
    let registrar = registry.registrar(forPlugin: "NativeCameraPlugin")
    registrar.register(
      NativeCameraViewFactory(messenger: registrar.messenger()),
      withId: "pose_camera/native_camera_view"
    )
  }
}

final class NativeCameraViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    NativeCameraPlatformView(frame: frame, viewId: viewId, messenger: messenger)
  }
}

final class CameraPreviewView: UIView {
  override class var layerClass: AnyClass {
    AVCaptureVideoPreviewLayer.self
  }

  var previewLayer: AVCaptureVideoPreviewLayer {
    layer as! AVCaptureVideoPreviewLayer
  }
}

final class NativeCameraPlatformView: NSObject, FlutterPlatformView, AVCapturePhotoCaptureDelegate, AVCaptureVideoDataOutputSampleBufferDelegate {
  private let previewView: CameraPreviewView
  private let session = AVCaptureSession()
  private let photoOutput = AVCapturePhotoOutput()
  private let videoOutput = AVCaptureVideoDataOutput()
  private let sessionQueue = DispatchQueue(label: "pose_camera.ios.session")
  private let analysisQueue = DispatchQueue(label: "pose_camera.ios.analysis")
  private let channel: FlutterMethodChannel

  private var currentPosition: AVCaptureDevice.Position = .back
  private var flashMode = "off"
  private var poseAssistEnabled = true
  private var captureResult: FlutterResult?

  init(frame: CGRect, viewId: Int64, messenger: FlutterBinaryMessenger) {
    previewView = CameraPreviewView(frame: frame)
    channel = FlutterMethodChannel(
      name: "pose_camera/native_camera_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    previewView.previewLayer.videoGravity = .resizeAspectFill
    previewView.previewLayer.session = session
    channel.setMethodCallHandler(handle)
  }

  func view() -> UIView {
    previewView
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initialize":
      start(result: result)
    case "takePicture":
      takePicture(result: result)
    case "switchCamera":
      switchCamera(result: result)
    case "setFlashMode":
      if let args = call.arguments as? [String: Any],
         let mode = args["mode"] as? String {
        flashMode = mode
      }
      result(cameraState())
      emitState()
    case "setZoomLevel":
      let args = call.arguments as? [String: Any]
      let zoom = args?["zoom"] as? Double ?? 1
      setZoom(zoom, result: result)
    case "setPoseAssistEnabled":
      if let args = call.arguments as? [String: Any],
         let enabled = args["enabled"] as? Bool {
        poseAssistEnabled = enabled
      }
      result(nil)
    case "dispose":
      dispose()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func start(result: @escaping FlutterResult) {
    guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else {
      result(cameraState(permissionDenied: true))
      return
    }

    sessionQueue.async {
      self.configureSession(position: self.currentPosition)
      self.session.startRunning()
      DispatchQueue.main.async {
        result(self.cameraState())
        self.emitState()
      }
    }
  }

  private func configureSession(position: AVCaptureDevice.Position) {
    session.beginConfiguration()
    session.sessionPreset = .photo

    for input in session.inputs {
      session.removeInput(input)
    }
    for output in session.outputs {
      session.removeOutput(output)
    }

    guard let device = bestDevice(position: position),
          let input = try? AVCaptureDeviceInput(device: device),
          session.canAddInput(input) else {
      session.commitConfiguration()
      return
    }

    session.addInput(input)

    if session.canAddOutput(photoOutput) {
      session.addOutput(photoOutput)
      photoOutput.isHighResolutionCaptureEnabled = true
      if #available(iOS 13.0, *) {
        photoOutput.maxPhotoQualityPrioritization = .quality
      }
    }

    videoOutput.alwaysDiscardsLateVideoFrames = true
    videoOutput.setSampleBufferDelegate(self, queue: analysisQueue)
    if session.canAddOutput(videoOutput) {
      session.addOutput(videoOutput)
    }

    currentPosition = position
    session.commitConfiguration()
  }

  private func bestDevice(position: AVCaptureDevice.Position) -> AVCaptureDevice? {
    let discovery = AVCaptureDevice.DiscoverySession(
      deviceTypes: [
        .builtInTripleCamera,
        .builtInDualWideCamera,
        .builtInDualCamera,
        .builtInWideAngleCamera,
        .builtInUltraWideCamera,
      ],
      mediaType: .video,
      position: position
    )
    return discovery.devices.first
  }

  private func takePicture(result: @escaping FlutterResult) {
    guard captureResult == nil else {
      result(FlutterError(code: "busy", message: "Camera is already capturing", details: nil))
      return
    }

    let settings = AVCapturePhotoSettings()
    settings.isHighResolutionPhotoEnabled = true
    settings.flashMode = avFlashMode()
    if #available(iOS 13.0, *) {
      settings.photoQualityPrioritization = .quality
    }

    captureResult = result
    photoOutput.capturePhoto(with: settings, delegate: self)
  }

  func photoOutput(
    _ output: AVCapturePhotoOutput,
    didFinishProcessingPhoto photo: AVCapturePhoto,
    error: Error?
  ) {
    if let error {
      captureResult?(FlutterError(code: "capture_failed", message: error.localizedDescription, details: nil))
      captureResult = nil
      return
    }

    guard let data = photo.fileDataRepresentation() else {
      captureResult?(FlutterError(code: "capture_failed", message: "Photo data is empty", details: nil))
      captureResult = nil
      return
    }

    do {
      let directory = try FileManager.default.url(
        for: .documentDirectory,
        in: .userDomainMask,
        appropriateFor: nil,
        create: true
      )
      let fileURL = directory.appendingPathComponent("pose_duck_\(Int(Date().timeIntervalSince1970 * 1000)).jpg")
      try data.write(to: fileURL, options: .atomic)
      captureResult?(fileURL.path)
    } catch {
      captureResult?(FlutterError(code: "save_failed", message: error.localizedDescription, details: nil))
    }
    captureResult = nil
  }

  func captureOutput(
    _ output: AVCaptureOutput,
    didOutput sampleBuffer: CMSampleBuffer,
    from connection: AVCaptureConnection
  ) {
    guard poseAssistEnabled else { return }
    // Reserved for low-resolution pose analysis. The high-quality photo
    // output remains independent from this sidecar stream.
  }

  private func switchCamera(result: @escaping FlutterResult) {
    let nextPosition: AVCaptureDevice.Position = currentPosition == .back ? .front : .back
    sessionQueue.async {
      self.configureSession(position: nextPosition)
      DispatchQueue.main.async {
        result(self.cameraState())
        self.emitState()
      }
    }
  }

  private func setZoom(_ zoom: Double, result: @escaping FlutterResult) {
    sessionQueue.async {
      guard let device = (self.session.inputs.first as? AVCaptureDeviceInput)?.device else {
        DispatchQueue.main.async { result(self.cameraState()) }
        return
      }

      do {
        try device.lockForConfiguration()
        let factor = min(max(CGFloat(zoom), device.minAvailableVideoZoomFactor), device.maxAvailableVideoZoomFactor)
        device.videoZoomFactor = factor
        device.unlockForConfiguration()
      } catch {}

      DispatchQueue.main.async {
        result(self.cameraState())
        self.emitState()
      }
    }
  }

  private func avFlashMode() -> AVCaptureDevice.FlashMode {
    switch flashMode {
    case "auto": return .auto
    case "on", "torch": return .on
    default: return .off
    }
  }

  private func cameraState(permissionDenied: Bool = false) -> [String: Any] {
    let device = (session.inputs.first as? AVCaptureDeviceInput)?.device
    let minZoom = Double(device?.minAvailableVideoZoomFactor ?? 1)
    let maxZoom = Double(min(device?.maxAvailableVideoZoomFactor ?? 1, 10))
    let currentZoom = Double(device?.videoZoomFactor ?? 1)
    let presets = [minZoom, 1, 2, 3, 5, maxZoom]
      .filter { $0 >= minZoom && $0 <= maxZoom }
      .reduce(into: [Double]()) { result, value in
        if !result.contains(where: { abs($0 - value) < 0.05 }) {
          result.append(value)
        }
      }
      .sorted()

    return [
      "isInitialized": session.isRunning,
      "permissionDenied": permissionDenied,
      "isFrontCamera": currentPosition == .front,
      "minZoom": minZoom,
      "maxZoom": maxZoom,
      "currentZoom": currentZoom,
      "flashMode": flashMode,
      "poseAssistEnabled": poseAssistEnabled,
      "zoomPresets": presets,
    ]
  }

  private func emitState() {
    channel.invokeMethod("stateChanged", arguments: cameraState())
  }

  private func dispose() {
    channel.setMethodCallHandler(nil)
    sessionQueue.async {
      if self.session.isRunning {
        self.session.stopRunning()
      }
    }
  }
}
