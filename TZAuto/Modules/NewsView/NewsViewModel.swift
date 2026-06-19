//
//  NewsViewModel.swift
//  TZAuto
//
//  Created by Alexander Orlov on 17.06.2026.
//

import UIKit
import Combine

//protocol NewsViewModelProtocol {
//    var currentPage: Int { get }
//    var newsObject: NewsObject? { get }
//    
//    func getData() async throws
//}

final class NewsViewModel: ObservableObject {
    var currentPage: Int = 10
    @Published var newsObject: NewsObject?
    private let networkService: NetworkService = .shared
    @Published var isLoading: Bool = true
    @Published var isFetching: Bool = false
    
    init() {}
    
    func getData() async throws {
        newsObject = try await networkService.getNews(currentPage)
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
//            self.newsObject = NewsObject(news: [
//                .init(id: 1, title: "Test title", fullURL: "https://ya.ru"),
//                .init(id: 2, title: "Test title 2", fullURL: "https://ya.ru"),
//                .init(id: 3, title: "Test title3", fullURL: "https://ya.ru"),
//                .init(id: 4, title: "Test title4", fullURL: "https://ya.ru"),
//                .init(id: 5, title: "Test title large title text", fullURL: "https://ya.ru"),
//                .init(id: 6, title: "Test title 6", fullURL: "https://ya.ru"),
//                .init(id: 7, title: "Test title 7 with some text more", fullURL: "https://ya.ru")
//            ], totalCount: 1234)
            self.isLoading.toggle()
//        }
    }
    
    func loadNextList() async throws {
        isFetching = true
        currentPage += 10
        let object = try await networkService.getNews(currentPage)
        newsObject = object
        isFetching.toggle()
    }
}
