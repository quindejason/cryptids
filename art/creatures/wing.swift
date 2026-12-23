import AppKit
// One tattered moth wing, spread flat: root at the left middle, tip at the upper right.
// Colour picture with a clear background, plus its relief as a second picture.
let out = CommandLine.arguments[1], W = 1024, H = 1024
func hash(_ x: Int, _ y: Int, _ s: Int) -> Double {
  var h = UInt64(bitPattern: Int64(x &* 374761393 &+ y &* 668265263 &+ s &* 1274126177))
  h = (h ^ (h >> 13)) &* 1274126177; h ^= h >> 16; h = h &* 0x9E3779B97F4A7C15; h ^= h >> 32
  return Double(h & 0xffffff) / Double(0xffffff) }
func noise(_ x: Double, _ y: Double, _ s: Int) -> Double {
  let xi = floor(x), yi = floor(y); var fx = x - xi, fy = y - yi
  fx = fx*fx*(3-2*fx); fy = fy*fy*(3-2*fy); let a = Int(xi), b = Int(yi)
  return (hash(a,b,s)*(1-fx)+hash(a+1,b,s)*fx)*(1-fy)+(hash(a,b+1,s)*(1-fx)+hash(a+1,b+1,s)*fx)*fy }
func fbm(_ x: Double, _ y: Double, _ s: Int, _ o: Int = 5) -> Double { var t = 0.0, a = 0.5, f = 1.0; for i in 0..<o { t += a*noise(x*f,y*f,s+i*17); a *= 0.5; f *= 2 }; return t / (1 - pow(0.5, Double(o))) }
func sm(_ a: Double, _ b: Double, _ x: Double) -> Double { let t = min(1,max(0,(x-a)/(b-a))); return t*t*(3-2*t) }
func mix(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b-a)*t }
let path = CGMutablePath() // y down, 0-1
path.move(to: CGPoint(x: 0.02, y: 0.44))
path.addCurve(to: CGPoint(x: 0.93, y: 0.07), control1: CGPoint(x: 0.25, y: 0.22), control2: CGPoint(x: 0.62, y: 0.02))
path.addCurve(to: CGPoint(x: 0.90, y: 0.36), control1: CGPoint(x: 1.0, y: 0.13), control2: CGPoint(x: 0.95, y: 0.28))
path.addCurve(to: CGPoint(x: 0.60, y: 0.60), control1: CGPoint(x: 0.82, y: 0.46), control2: CGPoint(x: 0.70, y: 0.50))
path.addCurve(to: CGPoint(x: 0.60, y: 0.90), control1: CGPoint(x: 0.68, y: 0.70), control2: CGPoint(x: 0.67, y: 0.83))
path.addCurve(to: CGPoint(x: 0.28, y: 0.88), control1: CGPoint(x: 0.50, y: 0.99), control2: CGPoint(x: 0.36, y: 0.97))
path.addCurve(to: CGPoint(x: 0.02, y: 0.54), control1: CGPoint(x: 0.16, y: 0.76), control2: CGPoint(x: 0.08, y: 0.64))
path.closeSubpath()
let gray = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!
gray.translateBy(x: 0, y: CGFloat(H)); gray.scaleBy(x: CGFloat(W), y: -CGFloat(H))
gray.setFillColor(gray: 1, alpha: 1); gray.addPath(path); gray.fillPath()
let mask = gray.data!.bindMemory(to: UInt8.self, capacity: W*H)
// distance to the outline, in pixels
var dist = [Float](repeating: 0, count: W*H); let big: Float = 1e5
for i in 0..<(W*H) { dist[i] = mask[i] > 127 ? big : 0 }
for y in 0..<H { for x in 0..<W { let i = y*W+x; if dist[i] > 0 { var d = dist[i]
  if x > 0 { d = min(d, dist[i-1]+1) }; if y > 0 { d = min(d, dist[i-W]+1); if x > 0 { d = min(d, dist[i-W-1]+1.414) }; if x < W-1 { d = min(d, dist[i-W+1]+1.414) } }; dist[i] = d } } }
for y in stride(from: H-1, through: 0, by: -1) { for x in stride(from: W-1, through: 0, by: -1) { let i = y*W+x; if dist[i] > 0 { var d = dist[i]
  if x < W-1 { d = min(d, dist[i+1]+1) }; if y < H-1 { d = min(d, dist[i+W]+1); if x < W-1 { d = min(d, dist[i+W+1]+1.414) }; if x > 0 { d = min(d, dist[i+W-1]+1.414) } }; dist[i] = d } } }
// veins fan out from the root
let ends: [(Double, Double, Double)] = [(0.93,0.09,-0.06),(0.95,0.18,-0.05),(0.93,0.28,-0.04),(0.88,0.37,-0.03),(0.78,0.45,-0.02),(0.66,0.54,0.0),(0.63,0.66,0.02),(0.65,0.78,0.04),(0.60,0.89,0.05),(0.47,0.95,0.05),(0.33,0.91,0.04)]
let vctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!
vctx.translateBy(x: 0, y: CGFloat(H)); vctx.scaleBy(x: CGFloat(W), y: -CGFloat(H)); vctx.setLineCap(.round)
for (ex, ey, b) in ends { var last = CGPoint(x: 0.03, y: 0.49)
  for i in 1...60 { let t = Double(i)/60; let px = mix(0.03, ex, t), py = mix(0.49, ey, t) + b * sin(t * .pi) * 1.4 + 0.004*sin(t*40+ex*30)
    vctx.setStrokeColor(gray: 1, alpha: 1); vctx.setLineWidth(CGFloat(0.0125 * (1 - 0.8*t))); vctx.move(to: last); let p = CGPoint(x: px, y: py); vctx.addLine(to: p); vctx.strokePath(); last = p
    if i % 9 == 4 && t > 0.3 { vctx.setLineWidth(0.0018); vctx.move(to: p); vctx.addLine(to: CGPoint(x: px + 0.012, y: py + 0.05)); vctx.strokePath() } } }
let vein = vctx.data!.bindMemory(to: UInt8.self, capacity: W*H)
func soft(_ x: Int, _ y: Int, _ r: Int) -> Double { var s = 0.0, n = 0.0; var j = -r; while j <= r { var i = -r; while i <= r { let u = min(W-1,max(0,x+i)), v = min(H-1,max(0,y+j)); s += Double(vein[v*W+u]); n += 1; i += 2 }; j += 2 }; return s/n/255 }
var px = [UInt8](repeating: 0, count: W*H*4), hgt = [Double](repeating: 0, count: W*H)
let holes: [(Double,Double,Double)] = [(0.74,0.33,0.030),(0.55,0.42,0.022),(0.50,0.80,0.034),(0.83,0.20,0.018),(0.38,0.70,0.016),(0.66,0.24,0.012),(0.42,0.88,0.020)]
for y in 0..<H { for x in 0..<W { let i = y*W+x, u = Double(x)/Double(W), v = Double(y)/Double(H)
  let d = Double(dist[i]), rx = u-0.03, ry = v-0.49, r = sqrt(rx*rx+ry*ry), ang = atan2(ry, rx)
  let outer = sm(0.35, 0.6, r)
  // torn edge: deep bites on the outer rim, none along the front edge or the root
  let front = sm(0.0, 0.10, v - (0.44 - 0.55*u + 0.16*u*u))
  let bite = (pow(fbm(u*16, v*16, 5, 4), 2.2) * 150 + pow(noise(ang*26, r*3, 8), 5) * 190) * outer * front
  var a = sm(0, 2.2, d - bite - 1)
  for (hx,hy,hr) in holes { let q = sqrt((u-hx)*(u-hx)+(v-hy)*(v-hy)) + (fbm(u*30, v*30, 3, 3)-0.5)*0.03; a *= sm(hr*0.9, hr*1.05, q) }
  // dust: fine scales laid along the veins
  let grain = fbm(ang*90, r*26, 21, 4)*0.6 + fbm(u*70, v*70, 4, 3)*0.4
  var L = 0.12 + 0.13*grain + 0.05*fbm(u*7, v*7, 11)
  // bands of pattern across the wing, like a death's-head moth
  let band = r + 0.05*sin(ang*7) + 0.03*(fbm(u*9,v*9,31)-0.5)
  let b1 = sm(0.045, 0, abs(band-0.42)), b2 = sm(0.03, 0, abs(band-0.60)), b3 = sm(0.06, 0, abs(band-0.76))
  L *= 1 - 0.55*b1 - 0.45*b2; L += 0.10*b3*grain
  var R = L*1.06, G = L*0.95, B = L*0.84
  // the false eye on each wing
  let ex = (u-0.66)/0.075, ey = (v-0.265)/0.062, e = sqrt(ex*ex+ey*ey) + (grain-0.5)*0.16
  let halo = sm(1.55,1.1,e)*sm(0.78,0.98,e), iris = sm(0.92,0.75,e), pupil = sm(0.46,0.34,e)
  R += halo*0.20; G += halo*0.16; B += halo*0.10
  R = mix(R, 0.27, iris); G = mix(G, 0.075, iris); B = mix(B, 0.04, iris)
  R = mix(R, 0.012, pupil); G = mix(G, 0.01, pupil); B = mix(B, 0.01, pupil)
  let vv = Double(vein[i])/255, around = soft(x, y, 9)
  let k = 1 - 0.45*around; R *= k; G *= k; B *= k
  R = mix(R, 0.085, vv*0.85); G = mix(G, 0.07, vv*0.85); B = mix(B, 0.06, vv*0.85)
  let edge = sm(26, 0, d - bite); R *= 1-0.6*edge; G *= 1-0.62*edge; B *= 1-0.65*edge // singed rim
  let g = { (c: Double) -> UInt8 in UInt8(min(1, max(0, pow(c, 1/1.25))) * 255) }
  px[i*4] = g(R); px[i*4+1] = g(G); px[i*4+2] = g(B); px[i*4+3] = UInt8(a*255)
  hgt[i] = 1.6*around + 1.2*vv + 0.5*grain + 0.35*fbm(u*12, v*12, 77) } }
func write(_ p: [UInt8], _ name: String) { let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bitmapFormat: .alphaNonpremultiplied, bytesPerRow: W*4, bitsPerPixel: 32)!
  rep.bitmapData!.update(from: p, count: p.count); try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out + "/" + name + ".png")) }
write(px, "wing")
var nm = [UInt8](repeating: 255, count: W*H*4)
for y in 0..<H { for x in 0..<W { let i = y*W+x
  let dx = hgt[y*W+min(W-1,x+1)] - hgt[y*W+max(0,x-1)], dy = hgt[min(H-1,y+1)*W+x] - hgt[max(0,y-1)*W+x]
  let nx = -dx*2.2, ny = dy*2.2, l = sqrt(nx*nx+ny*ny+1)
  nm[i*4] = UInt8((nx/l*0.5+0.5)*255); nm[i*4+1] = UInt8((ny/l*0.5+0.5)*255); nm[i*4+2] = UInt8((1/l*0.5+0.5)*255) } }
write(nm, "wing_relief")
