//
//  NetworkService.swift
//  TZAuto
//
//  Created by Alexander Orlov on 17.06.2026.
//

import UIKit
import Foundation

public final class NetworkService: NSObject {
    public static let shared: NetworkService = .init()
    private var session: URLSession = .shared
    
    public override init() {}
    
    public func getNews(_ page: Int) async throws -> NewsObject {
        try await sendRequest("https://webapi.autodoc.ru/api/news/1/\(page)",
                              model: NewsObject.self)
    }
    
    public func getImage(_ url: String) async throws -> UIImage {
        guard let url = URL(string: url) else { throw NSError(domain: "API Error", code: 1000) }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        let (data, _) = try await session.data(for: request)
        guard let image = UIImage(data: data, scale: 2.0) else { throw NSError(domain: "Image load error", code: 1002) }
        return image
    }
}

private extension NetworkService {
    func sendRequest<T: Codable>(_ url: String, method: String = "GET", headers: [String : String] = [:], params: [String : Any] = [:], model: T.Type) async throws -> T {
        guard let url = URL(string: url) else { throw NSError(domain: "API Error", code: 1000) }
        var request = URLRequest(url: url)
        request.httpMethod = method
        if method == "GET" {
            request.url = request.url?.appending(queryItems: params.map({ (item) -> URLQueryItem in
                    .init(name: item.key, value: "\(item.value)")
            }))
        } else {
            request.httpBody = try? JSONSerialization.data(withJSONObject: params, options: [])
        }
        let (data, _) = try await session.data(for: request)
        do {
            let json = try JSONDecoder().decode(T.self, from: data)
            return json
        } catch let DecodingError.dataCorrupted(context) {
            print(context)
        } catch let DecodingError.keyNotFound(key, context) {
            print("Key '\(key)' not found:", context.debugDescription)
            print("codingPath:", context.codingPath)
        } catch let DecodingError.valueNotFound(value, context) {
            print("Value '\(value)' not found:", context.debugDescription)
            print("codingPath:", context.codingPath)
        } catch let DecodingError.typeMismatch(type, context) {
            print("Type '\(type)' mismatch:", context.debugDescription)
            print("codingPath:", context.codingPath)
        } catch {
            print("Decode error")
        }
        throw NSError(domain: "Decoding error", code: 1001)
    }
}
