//
//  ImageService.swift
//  TZAuto
//
//  Created by Alexander Orlov on 18.06.2026.
//

import UIKit

final class ImageService {
    
    public static let shared: ImageService = .init()
    private let imageCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 50
        cache.totalCostLimit = 1024*1024*20
        return cache
    }()
    private let queue: DispatchQueue = .init(label: "image-queue")
    
    init() {}
    
    func getImage(_ url: String) async throws -> UIImage {
        if let cachedImage = await readFromCache(url) {
            return cachedImage
        }
        let image = try await NetworkService.shared.getImage(url)
        await saveToCache(image, url: url)
        return image
    }
}
// MARK: Cache work
private extension ImageService {
    func saveToCache(_ image: UIImage, url: String) async {
        imageCache.setObject(image, forKey: url as NSString)
    }
    
    func readFromCache(_ url: String) async -> UIImage? {
        imageCache.object(forKey: url as NSString)
    }
}
