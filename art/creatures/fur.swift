import AppKit
// A sheet of 4 clumps of animal hair, roots at the top, tips at the bottom, clear between
// the strands. Light grey, so the game can tint it to match the skin underneath.
let out = CommandLine.arguments[1], W = 1024, H = 1024, cols = 4
struct Rand { var s: UInt64
  mutating func next() -> Double { s = s &* 6364136223846793005 &+ 1442695040888963407; return Double((s >> 33) & 0x7fffffff) / Double(0x7fffffff) }
  mutating func r(_ a: Double, _ b: Double) -> Double { a + (b - a) * next() } }
var rng = Rand(s: 99)
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.setLineCap(.round)
let cw = Double(W) / Double(cols)
for c in 0..<cols {
  let x0 = Double(c) * cw
  ctx.saveGState(); ctx.clip(to: CGRect(x: x0 + 3, y: 0, width: cw - 6, height: Double(H)))
  // clumps gather their strands toward shared tips
  let tips = (0..<(4 + c)).map { _ in (rng.r(0.16, 0.84), rng.r(0.62, 1.0)) }
  for layer in 0..<3 {
    for _ in 0..<(150 - layer * 25) {
      let root = rng.r(0.10, 0.90), tip = tips[Int(rng.next() * Double(tips.count)) % tips.count]
      let len = min(1.0, tip.1 * rng.r(0.62, 1.03)) * Double(H) * 0.985
      let end = tip.0 + rng.r(-0.09, 0.09), bend = rng.r(-0.10, 0.10)
      let shade = 0.34 + 0.22 * Double(layer) + rng.r(-0.10, 0.12)
      var last = CGPoint(x: x0 + root * cw, y: Double(H) + 4)
      let n = 26, w0 = rng.r(2.4, 5.2)
      for i in 1...n {
        let t = Double(i) / Double(n)
        let gather = t * t * (3 - 2 * t)
        let x = x0 + (root + (end - root) * gather + bend * sin(t * 3.1) + 0.012 * sin(t * 17 + root * 40)) * cw
        let p = CGPoint(x: x, y: Double(H) - len * t)
        let k = min(1, shade * (0.55 + 0.6 * t))
        ctx.setStrokeColor(red: k, green: k, blue: k, alpha: 1)
        ctx.setLineWidth(max(0.7, w0 * (1 - 0.86 * t)))
        ctx.move(to: last); ctx.addLine(to: p); ctx.strokePath(); last = p
      }
    }
  }
  ctx.restoreGState()
}
// give the clear pixels the colour of hair, so edges never show a dark or white rim
let p = ctx.data!.bindMemory(to: UInt8.self, capacity: W * H * 4)
var px = [UInt8](repeating: 0, count: W * H * 4)
for i in 0..<(W * H) { let a = Int(p[i*4+3]); let k = a > 0 ? min(255, Int(p[i*4]) * 255 / a) : 110
  px[i*4] = UInt8(k); px[i*4+1] = UInt8(k); px[i*4+2] = UInt8(k); px[i*4+3] = UInt8(a) }
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bitmapFormat: .alphaNonpremultiplied, bytesPerRow: W * 4, bitsPerPixel: 32)!
rep.bitmapData!.update(from: px, count: px.count)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
