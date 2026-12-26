// Only for linking: the name Preview imports. At run time the program loads the PaperKit of macOS.
import AppKit
open class PaperViewController: NSViewController {
	open func display(_ url: URL, readOnly: Bool) {}
}
