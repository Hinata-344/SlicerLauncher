import Cocoa

struct Target { let name: String; let path: String; let key: String }
let targets = [
    Target(name: "Fusion", path: NSHomeDirectory() + "/Applications/Autodesk Fusion.app", key: "1"),
    Target(name: "Creality Print", path: "/Applications/Creality Print.app", key: "2"),
    Target(name: "Cura", path: "/Applications/UltiMaker Cura v5.7.2.app", key: "3"),
]

// フルスクリーンのSpaceの上にもポップアップ表示できるパネル
class Pop: NSPanel {
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { NSApp.terminate(nil) }
    override func keyDown(with e: NSEvent) {
        if let c = e.characters, let t = targets.first(where: { $0.key == c }) { (NSApp.delegate as? Delegate)?.launch(t) }
        else { super.keyDown(with: e) }
    }
}

class Delegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var panel: Pop!

    func applicationDidFinishLaunching(_ n: Notification) {
        let w: CGFloat = 480, h: CGFloat = 220
        panel = Pop(contentRect: NSRect(x: 0, y: 0, width: w, height: h),
                    styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.isOpaque = false; panel.backgroundColor = .clear; panel.hasShadow = true
        panel.level = .popUpMenu
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.delegate = self

        let fx = NSVisualEffectView(frame: NSRect(x: 0, y: 0, width: w, height: h))
        fx.material = .hudWindow; fx.blendingMode = .behindWindow; fx.state = .active
        fx.wantsLayer = true; fx.layer?.cornerRadius = 22; fx.layer?.masksToBounds = true
        panel.contentView = fx

        let label = NSTextField(labelWithString: "起動するアプリを選んでください")
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabelColor
        label.frame = NSRect(x: 0, y: h - 40, width: w, height: 22)
        label.alignment = .center
        fx.addSubview(label)

        let bw: CGFloat = 138, gap: CGFloat = 12
        let x0 = (w - (bw * 3 + gap * 2)) / 2
        for (i, t) in targets.enumerated() {
            let b = NSButton(frame: NSRect(x: x0 + CGFloat(i) * (bw + gap), y: 22, width: bw, height: 150))
            b.isBordered = false
            b.imagePosition = .imageAbove
            b.title = "\(t.name)  (\(t.key))"
            b.font = .systemFont(ofSize: 13)
            let icon = NSWorkspace.shared.icon(forFile: t.path)
            icon.size = NSSize(width: 72, height: 72)
            b.image = icon
            b.tag = i
            b.target = self
            b.action = #selector(clicked(_:))
            b.wantsLayer = true
            b.layer?.cornerRadius = 14
            b.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.08).cgColor
            fx.addSubview(b)
        }

        // フルスクリーンのアプリがある画面(なければマウスのある画面)の中央
        let vf = targetScreen().frame
        panel.setFrameOrigin(NSPoint(x: vf.midX - w / 2, y: vf.midY - h / 2))
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func targetScreen() -> NSScreen {
        let me = ProcessInfo.processInfo.processIdentifier
        let primaryH = NSScreen.screens[0].frame.height
        if let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] {
            for w in list {
                guard (w[kCGWindowLayer as String] as? Int) == 0,
                      (w[kCGWindowOwnerPID as String] as? Int32) != me,
                      let bd = w[kCGWindowBounds as String] as? [String: CGFloat],
                      let x = bd["X"], let y = bd["Y"], let ww = bd["Width"], let hh = bd["Height"], ww > 200, hh > 200 else { continue }
                let c = NSPoint(x: x + ww / 2, y: primaryH - (y + hh / 2))
                if let s = NSScreen.screens.first(where: { NSMouseInRect(c, $0.frame, false) }) { return s }
            }
        }
        let m = NSEvent.mouseLocation
        return NSScreen.screens.first { NSMouseInRect(m, $0.frame, false) } ?? NSScreen.main ?? NSScreen.screens[0]
    }

    @objc func clicked(_ s: NSButton) { launch(targets[s.tag]) }

    func launch(_ t: Target) {
        let url = URL(fileURLWithPath: t.path)
        guard FileManager.default.fileExists(atPath: t.path) else {
            let a = NSAlert(); a.messageText = "\(t.name) が見つかりません"
            a.informativeText = t.path; a.runModal(); return
        }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration()) { _, err in
            DispatchQueue.main.async {
                if let err = err {
                    let a = NSAlert(); a.messageText = "起動に失敗しました"
                    a.informativeText = err.localizedDescription; a.runModal()
                } else { NSApp.terminate(nil) }
            }
        }
    }

    // パネルの外をクリックしたら閉じる(ポップアップ風)
    func windowDidResignKey(_ n: Notification) { NSApp.terminate(nil) }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)   // Dockに出さず、Spaceを切り替えさせない
let d = Delegate()
app.delegate = d
app.run()
