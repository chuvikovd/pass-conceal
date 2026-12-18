// pbcopy that marks the copy as concealed (org.nspasteboard.ConcealedType),
// so clipboard history (Spotlight's Cmd+Space+4, and other managers that follow
// the nspasteboard.org convention) skips it. Pasting works as usual.
//
// Reads text from stdin, like /usr/bin/pbcopy.
import AppKit

let data = FileHandle.standardInput.readDataToEndOfFile()
guard let text = String(data: data, encoding: .utf8) else { exit(1) }

let concealed = NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType")
let pb = NSPasteboard.general
pb.clearContents()
pb.declareTypes([.string, concealed], owner: nil)
pb.setString(text, forType: .string)
pb.setString("", forType: concealed)
