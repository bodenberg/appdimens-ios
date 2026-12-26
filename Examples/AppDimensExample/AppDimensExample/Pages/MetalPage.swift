import AppDimensDynamic
import MetalKit
import SwiftUI

/// One bar per strategy, with its length computed in the vertex shader from `AppDimensUniforms`.
struct MetalPage: View {
    @Environment(\.appDimensConfiguration) private var dimens

    var body: some View {
        let uniforms = AppDimensUniforms(dimens)
        DemoScroll {
            DemoCard("Drawn by the GPU", note: "Each bar is 40 points resolved by appdimens_power(u, 40) and its siblings. The longest one fills the width.") {
                if let device = MTLCreateSystemDefaultDevice() {
                    BarsView(device: device, uniforms: uniforms)
                        .frame(height: CGFloat(BarsRenderer.strategies.count) * 18)
                        .accessibilityElement()
                        .accessibilityLabel("Bars drawn with Metal")
                        .accessibilityIdentifier("metal.bars")
                } else {
                    Text("Metal is not available here.")
                }
            }
            DemoCard("The same factors on the CPU", note: "AppDimensUniforms(dimens).factor(strategy), from top to bottom") {
                ForEach(BarsRenderer.strategies, id: \.self) { strategy in
                    ValueRow(strategy.rawValue, "×\(Double(uniforms.factor(strategy)).shortText)", id: "metal.\(strategy.rawValue)")
                }
            }
        }
    }
}

@MainActor
final class BarsRenderer: NSObject, MTKViewDelegate {
    /// In the order of the `switch` in the shader.
    static let strategies: [DimensStrategy] = [
        .scaled, .auto, .power, .fluid, .interpolated, .logarithmic, .diagonal, .perimeter, .fit, .fill
    ]

    private static let shader = """
    struct BarVertex { float4 position [[position]]; float shade; };

    static float bar_length(constant AppDimensUniforms& u, uint index, float v) {
        switch (index) {
            case 0: return appdimens_sdp(u, v);
            case 1: return appdimens_auto(u, v);
            case 2: return appdimens_power(u, v);
            case 3: return appdimens_fluid(u, v);
            case 4: return appdimens_interpolated(u, v);
            case 5: return appdimens_logarithmic(u, v);
            case 6: return appdimens_diagonal(u, v);
            case 7: return appdimens_perimeter(u, v);
            case 8: return appdimens_fit(u, v);
            default: return appdimens_fill(u, v);
        }
    }

    vertex BarVertex bars_vertex(uint vertexId [[vertex_id]], uint index [[instance_id]],
                                 constant AppDimensUniforms& u [[buffer(0)]], constant uint& count [[buffer(1)]]) {
        float longest = 0;
        for (uint i = 0; i < count; i++) { longest = max(longest, bar_length(u, i, 40)); }
        float2 corner = float2(vertexId & 1, vertexId >> 1);
        float x = corner.x * bar_length(u, index, 40) / longest;
        float y = (float(index) + 0.15 + corner.y * 0.7) / float(count);
        BarVertex out;
        out.position = float4(x * 2 - 1, 1 - y * 2, 0, 1);
        out.shade = float(index) / float(count);
        return out;
    }

    fragment float4 bars_fragment(BarVertex in [[stage_in]]) {
        return float4(mix(float3(0.20, 0.45, 0.95), float3(0.55, 0.30, 0.90), in.shade), 1);
    }
    """

    private let queue: MTLCommandQueue
    private let pipeline: MTLRenderPipelineState
    var uniforms: AppDimensUniforms

    init(device: MTLDevice, format: MTLPixelFormat, uniforms: AppDimensUniforms) throws {
        guard let queue = device.makeCommandQueue() else { throw CocoaError(.featureUnsupported) }
        // The library adds the struct and its functions before this shader.
        let library = try AppDimensMetal.makeLibrary(device: device, additionalSource: Self.shader)
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = library.makeFunction(name: "bars_vertex")
        descriptor.fragmentFunction = library.makeFunction(name: "bars_fragment")
        descriptor.colorAttachments[0].pixelFormat = format
        self.queue = queue
        self.pipeline = try device.makeRenderPipelineState(descriptor: descriptor)
        self.uniforms = uniforms
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let pass = view.currentRenderPassDescriptor, let drawable = view.currentDrawable,
              let commands = queue.makeCommandBuffer(),
              let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return }
        var count = UInt32(Self.strategies.count)
        encoder.setRenderPipelineState(pipeline)
        encoder.setAppDimensUniforms(uniforms, index: 0)
        encoder.setVertexBytes(&count, length: MemoryLayout<UInt32>.size, index: 1)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4, instanceCount: Self.strategies.count)
        encoder.endEncoding()
        commands.present(drawable)
        commands.commit()
    }
}

private struct BarsView {
    let device: MTLDevice
    let uniforms: AppDimensUniforms

    @MainActor func makeView(_ coordinator: Coordinator) -> MTKView {
        let view = MTKView(frame: .zero, device: device)
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        // Drawn only when the window changes.
        view.enableSetNeedsDisplay = true
        view.isPaused = true
        do {
            let renderer = try BarsRenderer(device: device, format: view.colorPixelFormat, uniforms: uniforms)
            coordinator.renderer = renderer
            view.delegate = renderer
        } catch {
            assertionFailure("The shader did not compile: \(error)")
        }
        return view
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    /// `MTKView` keeps its delegate weakly.
    final class Coordinator { var renderer: BarsRenderer? }
}

#if canImport(UIKit)
extension BarsView: UIViewRepresentable {
    func makeUIView(context: Context) -> MTKView {
        let view = makeView(context.coordinator)
        view.isOpaque = false
        return view
    }
    func updateUIView(_ view: MTKView, context: Context) {
        context.coordinator.renderer?.uniforms = uniforms
        view.setNeedsDisplay()
    }
}
#else
extension BarsView: NSViewRepresentable {
    func makeNSView(context: Context) -> MTKView {
        let view = makeView(context.coordinator)
        view.layer?.isOpaque = false
        return view
    }
    func updateNSView(_ view: MTKView, context: Context) {
        context.coordinator.renderer?.uniforms = uniforms
        view.needsDisplay = true
    }
}
#endif
