//
//  NewsSection.swift
//  TZAuto
//
//  Created by Alexander Orlov on 17.06.2026.
//

import UIKit

enum NewsSection: Hashable {
    case main
}

enum NewsItem: Hashable {
    case news(News)
    case loading
}
