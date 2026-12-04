import Cocoa
func draw(_ s: CGFloat) -> NSImage {
    let img = NSImage(size: NSSize(width: s, height: s))
    img.lockFocus()
    let u = s / 100
    func R(_ x: CGFloat,_ y: CGFloat,_ w: CGFloat,_ h: CGFloat) -> NSRect { NSRect(x: x*u, y: y*u, width: w*u, height: h*u) }
    // background
    let bg = NSBezierPath(roundedRect: R(4,4,92,92), xRadius: 21*u, yRadius: 21*u)
    NSGradient(starting: NSColor(red:0.20,green:0.52,blue:0.95,alpha:1), ending: NSColor(red:0.10,green:0.22,blue:0.55,alpha:1))!.draw(in: bg, angle: -90)
    // K1Remain のメニューバーアイコンと同じ線画(16x16 を 64 に拡大して中央配置)
    NSColor.white.setFill(); NSColor.white.setStroke()
    let k = 4*u, ox = 18*u, oy = 18*u
    func P(_ x: CGFloat,_ y: CGFloat) -> NSPoint { NSPoint(x: ox + x*k, y: oy + y*k) }
    let frame = NSBezierPath(roundedRect: NSRect(x: ox + 1.5*k, y: oy + 1*k, width: 13*k, height: 14*k), xRadius: 1.5*k, yRadius: 1.5*k)
    frame.lineWidth = 1.4*k; frame.stroke()
    let gantry = NSBezierPath(); gantry.move(to: P(3, 11.5)); gantry.line(to: P(13, 11.5)); gantry.lineWidth = 1.2*k; gantry.stroke()
    let nz = NSBezierPath(); nz.move(to: P(6.5, 11.5)); nz.line(to: P(9.5, 11.5)); nz.line(to: P(8, 9)); nz.close(); nz.fill()
    let bed = NSBezierPath(); bed.move(to: P(3, 3.8)); bed.line(to: P(13, 3.8)); bed.lineWidth = 1.2*k; bed.stroke()
    NSBezierPath(rect: NSRect(x: ox + 6*k, y: oy + 4.4*k, width: 4*k, height: 2.4*k)).fill()
    img.unlockFocus(); return img
}
let dir = CommandLine.arguments[1]
try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
for (n, s) in [(16,16),(32,32),(64,64),(128,128),(256,256),(512,512),(1024,1024)] {
    let img = draw(CGFloat(s))
    let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
    let png = rep.representation(using: .png, properties: [:])!
    func w(_ name: String) { try! png.write(to: URL(fileURLWithPath: "\(dir)/\(name).png")) }
    switch n {
    case 16: w("icon_16x16")
    case 32: w("icon_16x16@2x"); w("icon_32x32")
    case 64: w("icon_32x32@2x")
    case 128: w("icon_128x128")
    case 256: w("icon_128x128@2x"); w("icon_256x256")
    case 512: w("icon_256x256@2x"); w("icon_512x512")
    default: w("icon_512x512@2x")
    }
}
