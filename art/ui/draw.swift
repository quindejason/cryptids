import AppKit
import CoreText
let out = CommandLine.arguments[1]
let fontDir = "/Applications/RobloxStudio.app/Contents/Resources/content/fonts/"
CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: fontDir + "SpecialElite-Regular.ttf") as CFURL, .process, nil)
let typeName = (CTFontManagerCreateFontDescriptorsFromURL(URL(fileURLWithPath: fontDir + "SpecialElite-Regular.ttf") as CFURL) as! [CTFontDescriptor])[0]
let space = CGColorSpace(name: CGColorSpace.sRGB)!

struct Rand { var s: UInt64; mutating func next() -> Double { s = s &* 6364136223846793005 &+ 1442695040888963407; return Double((s >> 33) & 0x7fffffff) / Double(0x7fffffff) }
  mutating func r(_ a: Double, _ b: Double) -> Double { a + (b - a) * next() } }
func hash(_ x: Int, _ y: Int, _ s: Int) -> Double {
  var h = UInt64(bitPattern: Int64(x &* 374761393 &+ y &* 668265263 &+ s &* 1274126177))
  h = (h ^ (h >> 13)) &* 1274126177; h ^= h >> 16; h = h &* 0x9E3779B97F4A7C15; h ^= h >> 32
  return Double(h & 0xffffff) / Double(0xffffff) }
func noise(_ x: Double, _ y: Double, _ s: Int) -> Double {
  let xi = floor(x), yi = floor(y); var fx = x - xi, fy = y - yi
  fx = fx*fx*(3-2*fx); fy = fy*fy*(3-2*fy); let a = Int(xi), b = Int(yi)
  return (hash(a,b,s)*(1-fx)+hash(a+1,b,s)*fx)*(1-fy)+(hash(a,b+1,s)*(1-fx)+hash(a+1,b+1,s)*fx)*fy }
func fbm(_ x: Double, _ y: Double, _ s: Int, _ o: Int = 5) -> Double {
  var t = 0.0, a = 0.5, f = 1.0; for i in 0..<o { t += a*noise(x*f,y*f,s+i*17); a *= 0.5; f *= 2 }; return t / (1 - pow(0.5, Double(o))) }
func smooth(_ a: Double, _ b: Double, _ x: Double) -> Double { let t = min(1,max(0,(x-a)/(b-a))); return t*t*(3-2*t) }

final class Canvas {
  let w: Int, h: Int, ctx: CGContext
  init(_ w: Int, _ h: Int) { self.w = w; self.h = h
    ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setAllowsAntialiasing(true); ctx.interpolationQuality = .high }
  // r,g,b,a not premultiplied, 0-1, y from the top
  func pixels(_ f: (Int, Int, inout Double, inout Double, inout Double, inout Double) -> Void) {
    let p = ctx.data!.bindMemory(to: UInt8.self, capacity: w*h*4)
    for y in 0..<h { for x in 0..<w { let i = (y*w+x)*4
      var a = Double(p[i+3])/255; let k = a > 0 ? 1/(a*255) : 0
      var r = Double(p[i])*k, g = Double(p[i+1])*k, b = Double(p[i+2])*k
      f(x,y,&r,&g,&b,&a); a = min(1,max(0,a))
      p[i] = UInt8(min(1,max(0,r))*a*255+0.5); p[i+1] = UInt8(min(1,max(0,g))*a*255+0.5); p[i+2] = UInt8(min(1,max(0,b))*a*255+0.5); p[i+3] = UInt8(a*255+0.5) } } }
  func save(_ name: String) { let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out + "/" + name + ".png")) }
  func text(_ s: String, size: CGFloat, cx: CGFloat, cy: CGFloat, kern: CGFloat = 0, color: CGColor = CGColor(red: 1, green: 1, blue: 1, alpha: 1), fat: CGFloat = 0) {
    let f = CTFontCreateWithFontDescriptor(typeName, size, nil)
    var at: [NSAttributedString.Key: Any] = [.font: f, .kern: kern, NSAttributedString.Key(kCTForegroundColorAttributeName as String): color]
    if fat != 0 { at[NSAttributedString.Key(kCTStrokeWidthAttributeName as String)] = -fat; at[NSAttributedString.Key(kCTStrokeColorAttributeName as String)] = color }
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: at))
    let b = CTLineGetImageBounds(line, ctx)
    ctx.textPosition = .zero
    let b2 = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    _ = b
    ctx.textPosition = CGPoint(x: cx - b2.midX, y: cy - b2.midY); CTLineDraw(line, ctx) }
}
let white = CGColor(red: 1, green: 1, blue: 1, alpha: 1)

// ---- paper
func paper(_ name: String, _ w: Int, _ h: Int, _ seed: Int, folds: Bool) {
  let c = Canvas(w,h); var rnd = Rand(s: UInt64(seed))
  var rings: [(Double,Double,Double,Double)] = []
  for _ in 0..<3 { rings.append((rnd.r(0,Double(w)), rnd.r(0,Double(h)), rnd.r(40,110), rnd.r(0.02,0.07))) }
  c.pixels { x,y,r,g,b,a in
    let X = Double(x), Y = Double(y), W = Double(w), H = Double(h)
    let big = fbm(X/260, Y/260, seed), mid = fbm(X/46, Y/46, seed+5), fine = hash(x,y,seed+9)
    var v = 1.0 - 0.12*(big-0.5)*2 - 0.05*(mid-0.5)*2 - 0.035*(fine-0.5)*2
    var warm = 0.0
    let wob = 12*fbm(X/60,Y/60,seed+3)
    let e = min(min(X, W-1-X), min(Y, H-1-Y))
    let edge = 1 - smooth(0, 70, e + wob*2 - 10); v -= 0.17*edge; warm += 0.10*edge
    let blot = smooth(0.60,0.78,fbm(X/120+7,Y/120+3,seed+31)); v -= 0.09*blot; warm += 0.07*blot
    for q in rings { let d = hypot(X-q.0, Y-q.1) + 10*(mid-0.5); let ring = exp(-pow((d-q.2)/3.0,2)); v -= ring*q.3*2; if d < q.2 { v -= q.3*0.5 }; warm += ring*q.3 }
    if folds { for f in [(X, W*0.5), (Y, H*0.335), (Y, H*0.668)] { let d = f.0-f.1; v -= 0.10*exp(-d*d/3) ; v += 0.05*exp(-pow((d-3)/3,2)); v -= 0.02*exp(-abs(d)/22) } }
    if hash(x/2,y/2,seed+77) > 0.9992 { v -= 0.25 }
    r = 0.875*v + 0.0; g = (0.832 - warm*0.35)*v; b = (0.722 - warm*0.75)*v
    a = smooth(0.2, 1.6, e - 3.0*fbm(X/9,Y/9,seed+51)) }
  let ctx = c.ctx; ctx.setLineWidth(0.7)
  for _ in 0..<500 { let x = rnd.r(4,Double(w)-4), y = rnd.r(4,Double(h)-4), t = rnd.r(0,6.28), l = rnd.r(4,16)
    ctx.setStrokeColor(CGColor(red: 0.35, green: 0.28, blue: 0.18, alpha: CGFloat(rnd.r(0.04,0.16))))
    ctx.move(to: CGPoint(x: x, y: y)); ctx.addQuadCurve(to: CGPoint(x: x+cos(t)*l, y: y+sin(t)*l), control: CGPoint(x: x+cos(t+0.6)*l*0.5, y: y+sin(t+0.6)*l*0.5)); ctx.strokePath() }
  c.save(name) }
paper("paper", 768, 1024, 11, folds: true)
paper("scrap", 768, 256, 42, folds: false)

// ---- vignette and grain
do { let c = Canvas(1024,576); c.pixels { x,y,r,g,b,a in
  let dx = (Double(x)/1023-0.5)*2, dy = (Double(y)/575-0.5)*2
  let d = pow(pow(abs(dx),2.4)+pow(abs(dy),2.4), 1/2.4)
  r=1;g=1;b=1; a = smooth(0.42,1.22,d) + (hash(x,y,3)-0.5)/90 }; c.save("vignette") }
do { let c = Canvas(256,256); c.pixels { x,y,r,g,b,a in
  let n = (hash(x,y,1)+hash(x,y,2)+hash(x/2,y/2,4)*0.8)/2.8 - 0.5
  let v = n > 0 ? 1.0 : 0.0; r=v;g=v;b=v; a = min(1,abs(n)*1.5) }; c.save("grain") }

// ---- stamps
func stamp(_ name: String, _ s: String, _ w: Int, _ h: Int, _ size: CGFloat, _ seed: Int) {
  let c = Canvas(w,h); let ctx = c.ctx; ctx.setStrokeColor(white)
  let R = CGRect(x: 16, y: 16, width: w-32, height: h-32)
  ctx.setLineWidth(13); ctx.addPath(CGPath(roundedRect: R, cornerWidth: 12, cornerHeight: 12, transform: nil)); ctx.strokePath()
  ctx.setLineWidth(4); ctx.addPath(CGPath(roundedRect: R.insetBy(dx: 15, dy: 15), cornerWidth: 6, cornerHeight: 6, transform: nil)); ctx.strokePath()
  c.text(s, size: size, cx: CGFloat(w)/2, cy: CGFloat(h)/2, kern: size*0.05, fat: 5)
  c.pixels { x,y,r,g,b,a in
    let X = Double(x), Y = Double(y)
    let worn = smooth(0.30,0.52,fbm(X/70,Y/50,seed)), speck = smooth(0.24,0.46,fbm(X/5,Y/5,seed+8,3)), fine = 0.72+0.28*hash(x,y,seed+2)
    a *= (0.25+0.75*worn)*speck*fine; r=1;g=1;b=1 }
  c.save(name) }
stamp("stamp_open", "OPEN", 512, 224, 150, 5)
stamp("stamp_closed", "CASE CLOSED", 1024, 208, 116, 9)
stamp("stamp_unsolved", "UNSOLVED", 800, 208, 122, 14)

// ---- claws: four long tapered cuts
func slash(_ ctx: CGContext, _ x: CGFloat, _ y: CGFloat, _ dx: CGFloat, _ dy: CGFloat, _ width: CGFloat, _ bend: CGFloat, _ rnd: inout Rand) {
  let n = 40; let L = hypot(dx,dy), nx = -dy/L, ny = dx/L; var l: [CGPoint] = [], r: [CGPoint] = []
  for i in 0...n { let t = CGFloat(i)/CGFloat(n); let wide = width*pow(sin(.pi*min(1,t*0.93+0.05)),0.75)
    let k = bend*sin(.pi*t); let px = x+dx*t+nx*k, py = y+dy*t+ny*k
    let j1 = CGFloat(rnd.r(0.65,1.1)), j2 = CGFloat(rnd.r(0.65,1.1))
    l.append(CGPoint(x: px+nx*wide*j1/2, y: py+ny*wide*j1/2)); r.append(CGPoint(x: px-nx*wide*j2/2, y: py-ny*wide*j2/2)) }
  ctx.move(to: l[0]); for p in l { ctx.addLine(to: p) }; for p in r.reversed() { ctx.addLine(to: p) }; ctx.closePath(); ctx.fillPath() }
do { let c = Canvas(512,512); var rnd = Rand(s: 77); c.ctx.setFillColor(white)
  for i in 0..<4 { let k = CGFloat(i); slash(c.ctx, 130+k*92, 480-abs(k-1.5)*22, -96+k*6, -430+abs(k-1.5)*34, 34-abs(k-1.4)*4, 16, &rnd) }
  c.save("claws") }

// ---- logo
do { let c = Canvas(1600,440); let ctx = c.ctx
  c.text("CRYPTIDS", size: 330, cx: 800, cy: 220, kern: 14, fat: 3)
  ctx.setBlendMode(.clear); ctx.setFillColor(white); var rnd = Rand(s: 5)
  for i in 0..<4 { let k = CGFloat(i); slash(ctx, 1140+k*62, 440-k*8, -210, -440, 15-abs(k-1.5)*2, 14, &rnd) }
  ctx.setBlendMode(.normal)
  c.pixels { x,y,r,g,b,a in let X = Double(x), Y = Double(y)
    let worn = smooth(0.26,0.44,fbm(X/90,Y/60,21)), speck = smooth(0.20,0.40,fbm(X/6,Y/6,33,3))
    a *= (0.45+0.55*worn)*(0.25+0.75*speck); r=1;g=1;b=1 }
  c.save("logo") }

// ---- paperclip
do { let c = Canvas(96,240); let ctx = c.ctx; ctx.setLineCap(.round); ctx.setLineJoin(.round)
  func clip(_ o: CGFloat) { ctx.move(to: CGPoint(x: 26+o, y: 70-o)); ctx.addLine(to: CGPoint(x: 26+o, y: 190-o)); ctx.addArc(center: CGPoint(x: 48+o, y: 190-o), radius: 22, startAngle: .pi, endAngle: 0, clockwise: true)
    ctx.addLine(to: CGPoint(x: 70+o, y: 40-o)); ctx.addArc(center: CGPoint(x: 53+o, y: 40-o), radius: 17, startAngle: 0, endAngle: .pi, clockwise: true); ctx.addLine(to: CGPoint(x: 36+o, y: 176-o))
    ctx.addArc(center: CGPoint(x: 47+o, y: 176-o), radius: 11, startAngle: .pi, endAngle: 0, clockwise: true); ctx.addLine(to: CGPoint(x: 58+o, y: 84-o)); ctx.strokePath() }
  ctx.setLineWidth(7); ctx.setStrokeColor(CGColor(red: 0, green: 0, blue: 0, alpha: 0.28)); clip(4)
  ctx.setLineWidth(7); ctx.setStrokeColor(CGColor(red: 0.36, green: 0.37, blue: 0.38, alpha: 1)); clip(0)
  ctx.setLineWidth(3); ctx.setStrokeColor(CGColor(red: 0.74, green: 0.75, blue: 0.75, alpha: 1)); clip(-1); c.save("clip") }

// ---- icons, 4 x 4 cells of 128
do { let c = Canvas(512,512); let ctx = c.ctx; ctx.setLineCap(.round); ctx.setLineJoin(.round); ctx.setFillColor(white); ctx.setStrokeColor(white); var rnd = Rand(s: 3)
  func cell(_ n: Int, _ f: () -> Void) { ctx.saveGState(); ctx.translateBy(x: CGFloat(n%4)*128, y: CGFloat(3-n/4)*128); f(); ctx.restoreGState() }
  func poly(_ p: [(CGFloat,CGFloat)], fill: Bool = true) { ctx.move(to: CGPoint(x: p[0].0, y: p[0].1)); for q in p.dropFirst() { ctx.addLine(to: CGPoint(x: q.0, y: q.1)) }; if fill { ctx.closePath(); ctx.fillPath() } else { ctx.strokePath() } }
  func line(_ w: CGFloat, _ p: [(CGFloat,CGFloat)]) { ctx.setLineWidth(w); poly(p, fill: false) }
  func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) { ctx.fillEllipse(in: CGRect(x: x-r, y: y-r, width: r*2, height: r*2)) }
  func cut(_ f: () -> Void) { ctx.setBlendMode(.clear); f(); ctx.setBlendMode(.normal) }
  cell(0) { ctx.translateBy(x: 64, y: 64); ctx.rotate(by: .pi/4); ctx.translateBy(x: -64, y: -64) // flashlight
    ctx.addPath(CGPath(roundedRect: CGRect(x: 18, y: 52, width: 50, height: 24), cornerWidth: 5, cornerHeight: 5, transform: nil)); ctx.fillPath()
    poly([(68,52),(84,40),(94,40),(94,88),(84,88),(68,76)]); line(5, [(104,64),(120,64)]); line(5, [(103,82),(116,92)]); line(5, [(103,46),(116,36)]); cut { dot(44,64,5) } }
  cell(1) { ctx.translateBy(x: 64, y: 64); ctx.rotate(by: -.pi/7); ctx.translateBy(x: -64, y: -64) // flare
    ctx.addPath(CGPath(roundedRect: CGRect(x: 54, y: 10, width: 20, height: 62), cornerWidth: 4, cornerHeight: 4, transform: nil)); ctx.fillPath(); cut { ctx.fill(CGRect(x: 50, y: 54, width: 28, height: 5)) }
    ctx.move(to: CGPoint(x: 64, y: 122)); ctx.addCurve(to: CGPoint(x: 64, y: 78), control1: CGPoint(x: 70, y: 106), control2: CGPoint(x: 92, y: 88)); ctx.addCurve(to: CGPoint(x: 64, y: 122), control1: CGPoint(x: 36, y: 88), control2: CGPoint(x: 58, y: 100)); ctx.fillPath()
    line(5, [(96,104),(108,112)]); line(5, [(32,104),(20,112)]); line(5, [(100,84),(114,84)]); line(5, [(28,84),(14,84)]) }
  cell(2) { dot(80,104,12); line(15, [(70,84),(56,56)]); line(10, [(70,82),(90,68),(104,76)]); line(10, [(68,82),(44,84),(34,66)]); line(12, [(57,56),(78,42),(70,16)]); line(12, [(56,56),(44,34),(18,34)]) } // run
  cell(3) { line(9, [(20,46),(20,20),(108,20),(108,46)]); line(9, [(64,106),(64,46)]); line(9, [(42,66),(64,44),(86,66)]) } // drop
  cell(4) { for i in 0..<4 { let k = CGFloat(i); slash(ctx, 34+k*23, 120-abs(k-1.5)*6, -22, -108+abs(k-1.5)*10, 12, 5, &rnd) } } // attack
  cell(5) { dot(64,46,1); ctx.fillEllipse(in: CGRect(x: 36, y: 20, width: 56, height: 46)); dot(26,72,12); dot(50,90,13); dot(78,90,13); dot(102,72,12); line(6, [(26,88),(24,104)]); line(6, [(50,106),(49,121)]); line(6, [(78,106),(79,121)]); line(6, [(102,88),(104,104)]) } // pounce: paw
  cell(6) { ctx.move(to: CGPoint(x: 64, y: 84)); ctx.addCurve(to: CGPoint(x: 4, y: 96), control1: CGPoint(x: 46, y: 110), control2: CGPoint(x: 22, y: 112)); ctx.addCurve(to: CGPoint(x: 40, y: 34), control1: CGPoint(x: 10, y: 66), control2: CGPoint(x: 20, y: 44)); ctx.addLine(to: CGPoint(x: 64, y: 20)); ctx.addLine(to: CGPoint(x: 88, y: 34)); ctx.addCurve(to: CGPoint(x: 124, y: 96), control1: CGPoint(x: 108, y: 44), control2: CGPoint(x: 118, y: 66)); ctx.addCurve(to: CGPoint(x: 64, y: 84), control1: CGPoint(x: 106, y: 112), control2: CGPoint(x: 82, y: 110)); ctx.fillPath(); cut { dot(54,66,6); dot(74,66,6); line(4, [(64,20),(64,46)]); line(4, [(40,38),(24,84)]); line(4, [(88,38),(104,84)]) } } // glide: moth
  cell(7) { ctx.addPath(CGPath(roundedRect: CGRect(x: 40, y: 56, width: 48, height: 40), cornerWidth: 10, cornerHeight: 10, transform: nil)); ctx.fillPath(); ctx.fill(CGRect(x: 50, y: 90, width: 28, height: 30)); cut { line(4, [(52,58),(52,78)]); line(4, [(64,58),(64,78)]); line(4, [(76,58),(76,78)]) }; line(7, [(16,30),(40,38),(52,24),(64,40),(78,22),(90,38),(112,30)]); line(6, [(26,52),(12,60)]); line(6, [(102,52),(116,60)]) } // slam
  cell(8) { for i in 0..<3 { let t = CGFloat(i) * .pi/3; let x = cos(t)*50, y = sin(t)*50; line(7, [(64-x,64-y),(64+x,64+y)]); for s in [CGFloat(1),-1] { let bx = 64+x*0.62*s, by = 64+y*0.62*s; let a = atan2(y*s,x*s); for q in [CGFloat(0.8),-0.8] { line(6, [(bx,by),(bx+cos(a+q)*17,by+sin(a+q)*17)]) } } } } // whiteout
  cell(9) { dot(64,88,22); ctx.move(to: CGPoint(x: 22, y: 16)); ctx.addCurve(to: CGPoint(x: 106, y: 16), control1: CGPoint(x: 22, y: 72), control2: CGPoint(x: 106, y: 72)); ctx.closePath(); ctx.fillPath() } // person
  cell(10) { line(13, [(28,28),(100,100)]); line(13, [(28,100),(100,28)]) } // cross
  cell(11) { ctx.move(to: CGPoint(x: 8, y: 64)); ctx.addQuadCurve(to: CGPoint(x: 120, y: 64), control: CGPoint(x: 64, y: 124)); ctx.addQuadCurve(to: CGPoint(x: 8, y: 64), control: CGPoint(x: 64, y: 4)); ctx.fillPath(); cut { dot(64,64,22) }; dot(64,64,12) } // eye
  cell(12) { ctx.move(to: CGPoint(x: 66, y: 122)); ctx.addCurve(to: CGPoint(x: 100, y: 48), control1: CGPoint(x: 68, y: 98), control2: CGPoint(x: 104, y: 84)); ctx.addCurve(to: CGPoint(x: 64, y: 8), control1: CGPoint(x: 100, y: 22), control2: CGPoint(x: 82, y: 8)); ctx.addCurve(to: CGPoint(x: 28, y: 46), control1: CGPoint(x: 44, y: 8), control2: CGPoint(x: 28, y: 24)); ctx.addCurve(to: CGPoint(x: 46, y: 80), control1: CGPoint(x: 28, y: 62), control2: CGPoint(x: 38, y: 72)); ctx.addCurve(to: CGPoint(x: 66, y: 122), control1: CGPoint(x: 58, y: 92), control2: CGPoint(x: 60, y: 104)); ctx.fillPath(); cut { ctx.fillEllipse(in: CGRect(x: 48, y: 14, width: 32, height: 40)) } } // flame
  cell(13) { ctx.addPath(CGPath(roundedRect: CGRect(x: 34, y: 12, width: 60, height: 104), cornerWidth: 30, cornerHeight: 30, transform: nil)); ctx.setLineWidth(8); ctx.strokePath(); ctx.saveGState(); ctx.addPath(CGPath(roundedRect: CGRect(x: 34, y: 12, width: 60, height: 104), cornerWidth: 30, cornerHeight: 30, transform: nil)); ctx.clip(); ctx.fill(CGRect(x: 34, y: 72, width: 30, height: 50)); ctx.restoreGState(); line(6, [(34,72),(94,72)]); line(6, [(64,72),(64,114)]) } // left mouse button
  cell(14) { line(9, [(20,66),(50,34),(108,98)]) } // check
  cell(15) { ctx.setLineWidth(8); ctx.strokeEllipse(in: CGRect(x: 14, y: 14, width: 100, height: 100)); line(8, [(64,92),(64,62),(86,48)]) } // clock
  c.save("icons") }

// ---- photos: silver prints of each map
func photo(_ name: String, _ file: String, _ crop: CGRect, _ seed: Int, _ gain: Double) {
  let img = NSImage(contentsOfFile: file)!; let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil)!.cropping(to: crop)!
  let c = Canvas(768,512); c.ctx.draw(cg, in: CGRect(x: 0, y: 0, width: 768, height: 512)); var rnd = Rand(s: UInt64(seed)); var cols: [Int: Double] = [:]
  for _ in 0..<7 { cols[Int(rnd.r(0,768))] = rnd.r(0.05,0.2) }
  c.pixels { x,y,r,g,b,a in let X = Double(x)/768, Y = Double(y)/512
    var l = (0.40*r+0.42*g+0.18*b)*gain; l = l/(l+0.42)*1.42; l = smooth(-0.05,1.02,l)
    let d = hypot((X-0.5)*1.25,(Y-0.5)*1.25); l *= 1 - 0.62*smooth(0.32,0.92,d)
    l += (hash(x,y,seed)-0.5)*0.11 + (hash(x/2,y/2,seed+1)-0.5)*0.05
    if let q = cols[x], fbm(Double(y)/40, Double(x), seed) > 0.45 { l += q }
    if fbm(X*36,Y*24,seed+4,3) > 0.80 { l += 0.16 }
    l = 0.05+0.90*min(1,max(0,l)); r = l*1.0; g = l*0.955; b = l*0.865; a = 1 }
  c.save(name) }
let T = CommandLine.arguments[2]
photo("photo_Chupacabra", T+"/mcp-Roblox_Studio-blob-1798017764810-nm155i.jpg", CGRect(x: 180, y: 30, width: 1300, height: 867), 3, 1.15)
photo("photo_Bigfoot", T+"/mcp-Roblox_Studio-blob-1798017771253-viaui1.jpg", CGRect(x: 330, y: 30, width: 1200, height: 800), 7, 1.7)
photo("photo_Yeti", T+"/mcp-Roblox_Studio-blob-1798017774335-3uoebb.jpg", CGRect(x: 330, y: 80, width: 1200, height: 800), 8, 1.7)
photo("photo_Mothman", T+"/"+CommandLine.arguments[3], CGRect(x: 330, y: 20, width: 1300, height: 867), 5, 2.0)
