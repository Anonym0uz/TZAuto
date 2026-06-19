//
//  NewsObject.swift
//  TZAuto
//
//  Created by Alexander Orlov on 17.06.2026.
//


import Foundation

// MARK: - NewsObject
public struct NewsObject: Codable, Hashable {
    
    public var news: [News]?
    public var totalCount: Int?

    public init(news: [News]? = nil, totalCount: Int? = nil) {
        self.news = news
        self.totalCount = totalCount
    }
    
    public static func == (lhs: NewsObject, rhs: NewsObject) -> Bool {
        lhs.news == rhs.news
    }
    
}

// MARK: - News
public struct News: Codable, Hashable {
    public var id: Int?
    public var title, description, publishedDate, url: String?
    public var fullURL: String?
    public var titleImageURL: String?
    public var categoryType: String?

    public enum CodingKeys: String, CodingKey {
        case id, title, description, publishedDate, url
        case fullURL = "fullUrl"
        case titleImageURL = "titleImageUrl"
        case categoryType
    }

    public init(id: Int? = nil,
                title: String? = nil,
                description: String? = nil,
                publishedDate: String? = nil,
                url: String? = nil,
                fullURL: String? = nil,
                titleImageURL: String? = nil,
                categoryType: String? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.publishedDate = publishedDate
        self.url = url
        self.fullURL = fullURL
        self.titleImageURL = titleImageURL
        self.categoryType = categoryType
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    public static func == (lhs: News, rhs: News) -> Bool {
        lhs.id ?? 0 == rhs.id ?? 0
    }
}
