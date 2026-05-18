import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow, NSDraggingDestination {
  private var methodChannel: FlutterMethodChannel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    methodChannel = FlutterMethodChannel(
      name: "igui/file_drop",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )

    registerForDraggedTypes([.fileURL])

    super.awakeFromNib()
  }

  func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
    if isValidDrop(sender) {
      methodChannel?.invokeMethod("draggingEntered", arguments: nil)
      return .copy
    }
    return []
  }

  func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
    return isValidDrop(sender) ? .copy : []
  }

  func draggingExited(_ sender: NSDraggingInfo?) {
    methodChannel?.invokeMethod("draggingExited", arguments: nil)
  }

  func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
    methodChannel?.invokeMethod("draggingExited", arguments: nil)
    guard let urls = sender.draggingPasteboard.readObjects(
      forClasses: [NSURL.self],
      options: [.urlReadingFileURLsOnly: true]
    ) as? [URL], let url = urls.first else { return false }
    methodChannel?.invokeMethod("fileDropped", arguments: url.path)
    return true
  }

  private func isValidDrop(_ sender: NSDraggingInfo) -> Bool {
    guard let urls = sender.draggingPasteboard.readObjects(
      forClasses: [NSURL.self],
      options: [.urlReadingFileURLsOnly: true]
    ) as? [URL], let url = urls.first else { return false }
    return url.pathExtension.lowercased() == "json"
  }
}
