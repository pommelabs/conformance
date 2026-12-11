import Metal
import QuartzCore
import UIKit

/// Draws a colourful triangle with Metal into a CAMetalLayer, and checks a
/// compute kernel: 1,024 threads add 1...1024 into an atomic counter.
class ViewController: UIViewController {
    private var device: MTLDevice?
    private var queue: MTLCommandQueue?
    private var pipeline: MTLRenderPipelineState?
    private let metalLayer = CAMetalLayer()
    private let label = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        metalLayer.pixelFormat = .bgra8Unorm
        view.layer.addSublayer(metalLayer)

        label.textAlignment = .center
        label.textColor = .white
        label.font = .boldSystemFont(ofSize: 20)
        label.numberOfLines = 0
        view.addSubview(label)

        guard let device = MTLCreateSystemDefaultDevice() else {
            label.text = "No Metal device"
            return
        }
        self.device = device
        metalLayer.device = device
        queue = device.makeCommandQueue()
        do {
            let library = try device.makeDefaultLibrary(bundle: .main)
            let d = MTLRenderPipelineDescriptor()
            d.vertexFunction = library.makeFunction(name: "triangle_vertex")
            d.fragmentFunction = library.makeFunction(name: "triangle_fragment")
            d.colorAttachments[0].pixelFormat = metalLayer.pixelFormat
            pipeline = try device.makeRenderPipelineState(descriptor: d)
            label.text = "Hello from Metal\n\(compute(library))"
        } catch {
            label.text = "Metal error: \(error.localizedDescription)"
        }
    }

    private func compute(_ library: MTLLibrary) -> String {
        guard let device, let queue,
              let fn = library.makeFunction(name: "sum_indices"),
              let state = try? device.makeComputePipelineState(function: fn),
              let total = device.makeBuffer(length: 4, options: .storageModeShared),
              let cb = queue.makeCommandBuffer(),
              let e = cb.makeComputeCommandEncoder() else { return "compute unavailable" }
        total.contents().storeBytes(of: UInt32(0), as: UInt32.self)
        e.setComputePipelineState(state)
        e.setBuffer(total, offset: 0, index: 0)
        e.dispatchThreadgroups(MTLSize(width: 16, height: 1, depth: 1),
                               threadsPerThreadgroup: MTLSize(width: 64, height: 1, depth: 1))
        e.endEncoding()
        cb.commit()
        cb.waitUntilCompleted()
        let sum = total.contents().load(as: UInt32.self)
        return "sum 1...1024 = \(sum) (\(sum == 524_800 ? "ok" : "expected 524800"))"
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let side = min(view.bounds.width, view.bounds.height) - 40
        metalLayer.frame = CGRect(x: (view.bounds.width - side) / 2, y: view.safeAreaInsets.top + 20, width: side, height: side)
        metalLayer.drawableSize = CGSize(width: side * view.contentScaleFactor, height: side * view.contentScaleFactor)
        label.frame = CGRect(x: 20, y: metalLayer.frame.maxY + 20, width: view.bounds.width - 40, height: 80)
        draw()
    }

    private func draw() {
        guard let pipeline, let queue, let drawable = metalLayer.nextDrawable(),
              let cb = queue.makeCommandBuffer() else { return }
        let rp = MTLRenderPassDescriptor()
        rp.colorAttachments[0].texture = drawable.texture
        rp.colorAttachments[0].loadAction = .clear
        rp.colorAttachments[0].clearColor = MTLClearColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1)
        rp.colorAttachments[0].storeAction = .store
        guard let e = cb.makeRenderCommandEncoder(descriptor: rp) else { return }
        var vertices = [
            HMVertex(position: SIMD2(0, 0.8), color: SIMD4(1, 0.3, 0.3, 1)),
            HMVertex(position: SIMD2(-0.7, -0.6), color: SIMD4(0.3, 1, 0.4, 1)),
            HMVertex(position: SIMD2(0.7, -0.6), color: SIMD4(0.3, 0.5, 1, 1)),
        ]
        var time: Float = 0.2
        e.setRenderPipelineState(pipeline)
        e.setVertexBytes(&vertices, length: MemoryLayout<HMVertex>.stride * vertices.count, index: Int(HMBufferVertices.rawValue))
        e.setVertexBytes(&time, length: MemoryLayout<Float>.size, index: Int(HMBufferTime.rawValue))
        e.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        e.endEncoding()
        cb.present(drawable)
        cb.commit()
    }
}
