import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let clipWriter = ClipWriter()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Keeps the screen on while the child traces (trace mode); see
    // lib/src/data/screen_awake.dart.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KalemoScreen") {
      let channel = FlutterMethodChannel(
        name: "kalemo/screen",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { call, result in
        if call.method == "keepOn" {
          UIApplication.shared.isIdleTimerDisabled = (call.arguments as? Bool) ?? false
          result(nil)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }

    // Writes the shareable clip; see lib/src/data/clip_writer.dart.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KalemoClip") {
      let channel = FlutterMethodChannel(
        name: "kalemo/clip",
        binaryMessenger: registrar.messenger()
      )
      let writer = clipWriter
      channel.setMethodCallHandler { call, result in
        writer.handle(call, result: result)
      }
    }
  }
}

/// Writes the RGBA frames Dart renders into an H.264 MP4 with AVAssetWriter
/// (the shareable clip). All work runs on one serial queue.
final class ClipWriter {
  private enum Failure: Error {
    case badArguments
    case noClip
    case cannotWrite(String)
  }

  private let queue = DispatchQueue(label: "com.guneslabs.kalemo.clip")
  private var writer: AVAssetWriter?
  private var input: AVAssetWriterInput?
  private var adaptor: AVAssetWriterInputPixelBufferAdaptor?
  private var url: URL?
  private var width = 0
  private var height = 0
  private var fps: Int32 = 30
  private var frames: Int64 = 0

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let method = call.method
    guard ["start", "frame", "finish", "cancel"].contains(method) else {
      result(FlutterMethodNotImplemented)
      return
    }
    let arguments = call.arguments
    queue.async {
      do {
        switch method {
        case "start":
          try self.start(arguments)
        case "frame":
          try self.add(arguments)
        case "finish":
          try self.finish()
        default:
          self.cancel()
        }
        DispatchQueue.main.async { result(nil) }
      } catch {
        self.cancel()
        let message = "\(error)"
        DispatchQueue.main.async {
          result(FlutterError(code: "clip", message: message, details: nil))
        }
      }
    }
  }

  private func start(_ arguments: Any?) throws {
    cancel()
    guard let args = arguments as? [String: Any],
      let path = args["path"] as? String,
      let w = args["width"] as? Int,
      let h = args["height"] as? Int,
      let f = args["fps"] as? Int
    else { throw Failure.badArguments }
    let target = URL(fileURLWithPath: path)
    try? FileManager.default.removeItem(at: target)
    let newWriter = try AVAssetWriter(outputURL: target, fileType: .mp4)
    let newInput = AVAssetWriterInput(
      mediaType: .video,
      outputSettings: [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: w,
        AVVideoHeightKey: h,
      ]
    )
    newInput.expectsMediaDataInRealTime = false
    let newAdaptor = AVAssetWriterInputPixelBufferAdaptor(
      assetWriterInput: newInput,
      sourcePixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
        kCVPixelBufferWidthKey as String: w,
        kCVPixelBufferHeightKey as String: h,
      ]
    )
    guard newWriter.canAdd(newInput) else { throw Failure.cannotWrite("input") }
    newWriter.add(newInput)
    guard newWriter.startWriting() else {
      throw Failure.cannotWrite(newWriter.error?.localizedDescription ?? "start")
    }
    newWriter.startSession(atSourceTime: .zero)
    writer = newWriter
    input = newInput
    adaptor = newAdaptor
    url = target
    width = w
    height = h
    fps = Int32(f)
    frames = 0
  }

  private func add(_ arguments: Any?) throws {
    guard let data = arguments as? FlutterStandardTypedData,
      let writer = writer,
      let input = input,
      let adaptor = adaptor
    else { throw Failure.noClip }
    guard data.data.count == width * height * 4 else { throw Failure.badArguments }
    var waits = 0
    while !input.isReadyForMoreMediaData {
      if writer.status != .writing || waits > 1000 {
        throw Failure.cannotWrite("not ready")
      }
      Thread.sleep(forTimeInterval: 0.005)
      waits += 1
    }
    guard let pool = adaptor.pixelBufferPool else { throw Failure.cannotWrite("pool") }
    var made: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &made)
    guard let pixels = made else { throw Failure.cannotWrite("buffer") }
    CVPixelBufferLockBaseAddress(pixels, [])
    if let base = CVPixelBufferGetBaseAddress(pixels) {
      let rowBytes = CVPixelBufferGetBytesPerRow(pixels)
      let out = base.assumingMemoryBound(to: UInt8.self)
      let w = width
      let h = height
      data.data.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
        let rgba = raw.bindMemory(to: UInt8.self)
        for y in 0..<h {
          let row = out + y * rowBytes
          var s = y * w * 4
          for x in 0..<w {
            let d = x * 4
            row[d] = rgba[s + 2]
            row[d + 1] = rgba[s + 1]
            row[d + 2] = rgba[s]
            row[d + 3] = 255
            s += 4
          }
        }
      }
    }
    CVPixelBufferUnlockBaseAddress(pixels, [])
    let time = CMTime(value: frames, timescale: fps)
    guard adaptor.append(pixels, withPresentationTime: time) else {
      throw Failure.cannotWrite(writer.error?.localizedDescription ?? "append")
    }
    frames += 1
  }

  private func finish() throws {
    guard let writer = writer, let input = input else { throw Failure.noClip }
    input.markAsFinished()
    let done = DispatchSemaphore(value: 0)
    writer.finishWriting { done.signal() }
    done.wait()
    let status = writer.status
    let message = writer.error?.localizedDescription
    self.writer = nil
    self.input = nil
    adaptor = nil
    url = nil
    guard status == .completed else { throw Failure.cannotWrite(message ?? "finish") }
  }

  private func cancel() {
    if let writer = writer, writer.status == .writing {
      writer.cancelWriting()
    }
    if let url = url {
      try? FileManager.default.removeItem(at: url)
    }
    writer = nil
    input = nil
    adaptor = nil
    url = nil
  }
}
