//
//  NewsViewItem.swift
//  TZAuto
//
//  Created by Alexander Orlov on 17.06.2026.
//

import UIKit

enum NewsLoadItem {
    case loading, normal
}

final class NewsViewItem: UICollectionViewCell {
    
    private var object: News?
    private var backView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .black.withAlphaComponent(0.1)
        view.clipsToBounds = true
        view.layer.cornerRadius = 10
        return view
    }()
    private var imageBackView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .black.withAlphaComponent(0.1)
        view.clipsToBounds = true
        view.layer.cornerRadius = 10
        return view
    }()
    private let titleImage: UIImageView = {
        let image = UIImageView()
        image.translatesAutoresizingMaskIntoConstraints = false
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        image.layer.cornerRadius = 10
        return image
    }()
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textColor = .black
        label.font = .systemFont(ofSize: 16, weight: .bold)
        return label
    }()
    private lazy var imageActivityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView()
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.style = .medium
        indicator.color = .black
        indicator.startAnimating()
        return indicator
    }()
    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView()
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.style = .medium
        indicator.color = .black
        indicator.startAnimating()
        return indicator
    }()
    private var type: NewsLoadItem = .loading
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(backView)
        backView.addSubview(activityIndicator)
        backView.addSubview(imageBackView)
        imageBackView.addSubview(titleImage)
        imageBackView.addSubview(imageActivityIndicator)
        imageBackView.bringSubviewToFront(imageActivityIndicator)
        backView.addSubview(titleLabel)
        contentView.addConstraints([
            backView.topAnchor.constraint(equalTo: contentView.topAnchor),
            backView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            backView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            backView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        backView.addConstraints([
            activityIndicator.centerXAnchor.constraint(equalTo: backView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: backView.centerYAnchor),
            
            imageBackView.topAnchor.constraint(equalTo: backView.topAnchor, constant: 5),
            imageBackView.leadingAnchor.constraint(equalTo: backView.leadingAnchor, constant: 5),
            imageBackView.trailingAnchor.constraint(equalTo: backView.trailingAnchor, constant: -5),
            imageBackView.heightAnchor.constraint(equalToConstant: 110),
            
            titleLabel.topAnchor.constraint(equalTo: titleImage.bottomAnchor, constant: 5),
            titleLabel.leadingAnchor.constraint(equalTo: backView.leadingAnchor, constant: 10),
            titleLabel.trailingAnchor.constraint(equalTo: backView.trailingAnchor, constant: -10),
            titleLabel.bottomAnchor.constraint(equalTo: backView.bottomAnchor, constant: -5)
        ])
        imageBackView.addConstraints([
            titleImage.topAnchor.constraint(equalTo: imageBackView.topAnchor),
            titleImage.leadingAnchor.constraint(equalTo: imageBackView.leadingAnchor),
            titleImage.trailingAnchor.constraint(equalTo: imageBackView.trailingAnchor),
            titleImage.bottomAnchor.constraint(equalTo: imageBackView.bottomAnchor),
            
            imageActivityIndicator.centerXAnchor.constraint(equalTo: imageBackView.centerXAnchor),
            imageActivityIndicator.centerYAnchor.constraint(equalTo: imageBackView.centerYAnchor)
        ])
        changeType(.loading)
    }
    
    public func updateModel(_ object: News) {
        self.object = object
        titleLabel.text = object.title
        if let imageUrl = object.titleImageURL, !imageUrl.isEmpty {
            self.imageActivityIndicator.alpha = 1
            Task(priority: .userInitiated) {
                let image = try await ImageService.shared.getImage(imageUrl)
                DispatchQueue.main.async {
                    self.titleImage.image = image
                    self.imageActivityIndicator.alpha = 0
                    self.imageActivityIndicator.stopAnimating()
                }
            }
        } else {
            DispatchQueue.main.async {
                self.titleImage.image = nil
                self.imageActivityIndicator.alpha = 1
            }
        }
        changeType(.normal)
    }
    public func getModel() -> News? { object }
    override func prepareForReuse() {
        super.prepareForReuse()
        DispatchQueue.main.async {
            self.titleImage.image = nil
        }
    }
    
    private func changeType(_ type: NewsLoadItem) {
        self.type = type
        switch type {
        case .loading:
            titleImage.alpha = 0
            titleLabel.alpha = 0
            activityIndicator.alpha = 1
            imageActivityIndicator.alpha = 1
            activityIndicator.startAnimating()
        case .normal:
            titleImage.alpha = 1
            titleLabel.alpha = 1
            activityIndicator.alpha = 0
            activityIndicator.stopAnimating()
        }
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

@available(iOS 17.0, *)
#Preview {
    let view = UIView(frame: .init(x: 0, y: 0, width: 500, height: 500))
    let cell = NewsViewItem(frame: .init(x: 0, y: 0, width: 250, height: 140))
    let cell2 = NewsViewItem(frame: .init(x: 0, y: 0, width: 250, height: 140))
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
        cell.updateModel(.init(id: 1234, title: "test", description: "test description", publishedDate: "12.12.2000", url: "https://ya.ru", fullURL: "https://ya.ru", titleImageURL: "https://avatars.mds.yandex.net/i?id=51fa32c5efd7e5e4ba950a4abf7a4159_l-5334840-images-thumbs&n=13", categoryType: "test"))
        cell2.updateModel(.init(id: 1234, title: "testasdasdadasdasdasdasdasdad", description: "test description", publishedDate: "12.12.2000", url: "https://ya.ru", fullURL: "https://ya.ru", titleImageURL: "https://t3.ftcdn.net/jpg/11/82/64/72/360_F_1182647248_KwUTzjlHCPlQVedc3fScamUGQDbXWnpd.jpg", categoryType: "test"))
    }
    cell.translatesAutoresizingMaskIntoConstraints = false
    cell2.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(cell)
    view.addSubview(cell2)
    view.addConstraints([
        cell.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 5),
        cell.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        cell.heightAnchor.constraint(equalToConstant: 223),
        cell.widthAnchor.constraint(equalToConstant: 170),
        cell2.leadingAnchor.constraint(equalTo: cell.trailingAnchor, constant: 5),
        cell2.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
        cell2.heightAnchor.constraint(equalToConstant: 223),
        cell2.widthAnchor.constraint(equalToConstant: 170)
    ])
    return view
}
