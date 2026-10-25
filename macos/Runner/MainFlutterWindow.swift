import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Automotive 16:9 widescreen dimensions (1280x720)
    var frame = self.frame
    frame.size = NSMakeSize(1280, 720)
    self.minSize = NSMakeSize(960, 540)
    self.setFrame(frame, display: true)
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
