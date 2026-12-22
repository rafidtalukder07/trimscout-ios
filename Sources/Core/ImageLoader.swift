import SwiftUI
import UIKit
import ImageIO

final class ImageCacheManager {
    static let shared = ImageCacheManager()

    private let memoryCache: NSCache<NSString, UIImage> = {
        let c = NSCache<NSString, UIImage>()
        c.countLimit = 260
        c.totalCostLimit = 90 * 1024 * 1024
        return c
    }()

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.urlCache = URLCache(
            memoryCapacity: 50 * 1024 * 1024,
            diskCapacity: 220 * 1024 * 1024,
            diskPath: "trimscout_img_cache"
        )
        config.requestCachePolicy = .returnCacheDataElseLoad
        config.timeoutIntervalForRequest = 10
        config.httpMaximumConnectionsPerHost = 12
        return URLSession(configuration: config)
    }()

    private init() {}

    func cachedImage(for key: String) -> UIImage? {
        memoryCache.object(forKey: key as NSString)
    }

    func loadImage(urlString: String, maxPixelDimension: CGFloat) async -> UIImage? {
        let cacheKey = "\(urlString)|\(Int(maxPixelDimension))"
        if let hit = memoryCache.object(forKey: cacheKey as NSString) {
            return hit
        }
        guard let url = TrimScoutAPI.resolveURL(urlString) else { return nil }

        do {
            let (data, response) = try await session.data(from: url)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode), data.count > 1000 else {
                return nil
            }
            let decoded: UIImage? = await Task.detached(priority: .userInitiated) {
                Self.downsample(data: data, maxDimension: maxPixelDimension)
            }.value
            if let img = decoded {
                let cost = Int(img.size.width * img.size.height * img.scale * img.scale * 4)
                memoryCache.setObject(img, forKey: cacheKey as NSString, cost: cost)
            }
            return decoded
        } catch {
            return nil
        }
    }

    private static func downsample(data: Data, maxDimension: CGFloat) -> UIImage? {
        let sourceOpts = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOpts) else {
            return UIImage(data: data)
        }
        let thumbOpts = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: max(200, Int(maxDimension)),
        ] as CFDictionary
        if let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbOpts) {
            return UIImage(cgImage: cgImage)
        }
        return UIImage(data: data)
    }
}

enum CarImageSize {
    case thumb
    case hero

    var maxPixels: CGFloat {
        self == .thumb ? 660 : 1440
    }
}

struct CachedCarImage: View {
    let urlString: String?
    let fallbackQuery: String
    var size: CarImageSize = .thumb
    var cornerRadius: CGFloat = 12
    var showScrim: Bool = false

    @State private var image: UIImage?
    @State private var failed = false

    private var optimizedPath: String {
        guard let raw = urlString, !raw.isEmpty else {
            let q = fallbackQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            return "/api/photo?q=\(q)\(size == .thumb ? "&size=thumb" : "")"
        }
        if size == .thumb && raw.hasPrefix("/api/photo") && !raw.contains("size=") {
            return raw + (raw.contains("?") ? "&size=thumb" : "?size=thumb")
        }
        return raw
    }

    private var fallbackPath: String {
        let q = fallbackQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return "/api/photo?q=\(q)\(size == .thumb ? "&size=thumb" : "")"
    }

    var body: some View {
        ZStack {
            Color.surfaceElevated

            if let img = image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .transition(.opacity.animation(.easeOut(duration: 0.18)))
            } else if failed {
                Image(systemName: "car.fill")
                    .font(.system(size: size == .thumb ? 22 : 34, weight: .medium))
                    .foregroundStyle(.white.opacity(0.28))
            } else {
                ShimmerOverlay()
            }

            if showScrim {
                LinearGradient(
                    colors: [.clear, .black.opacity(0.45), .black.opacity(0.92)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            }
        }
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .task(id: optimizedPath) {
            let key = "\(optimizedPath)|\(Int(size.maxPixels))"
            if let hit = ImageCacheManager.shared.cachedImage(for: key) {
                self.image = hit
                self.failed = false
                return
            }
            self.failed = false
            if let primary = await ImageCacheManager.shared.loadImage(
                urlString: optimizedPath,
                maxPixelDimension: size.maxPixels
            ) {
                withAnimation(.easeOut(duration: 0.18)) {
                    self.image = primary
                }
                return
            }
            if optimizedPath != fallbackPath,
               let backup = await ImageCacheManager.shared.loadImage(
                urlString: fallbackPath,
                maxPixelDimension: size.maxPixels
               ) {
                withAnimation(.easeOut(duration: 0.18)) {
                    self.image = backup
                }
                return
            }
            self.failed = true
        }
    }
}

private struct ShimmerOverlay: View {
    @State private var phase: CGFloat = -0.7

    var body: some View {
        GeometryReader { geo in
            LinearGradient(
                colors: [
                    Color.white.opacity(0.03),
                    Color.white.opacity(0.11),
                    Color.white.opacity(0.03),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: geo.size.width * 1.6)
            .offset(x: geo.size.width * phase)
            .onAppear {
                withAnimation(.linear(duration: 1.1).repeatForever(autoreverses: false)) {
                    phase = 1.2
                }
            }
        }
    }
}
