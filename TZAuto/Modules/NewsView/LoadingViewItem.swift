//
//  LoadingViewItem.swift
//  TZAuto
//
//  Created by Alexander Orlov on 18.06.2026.
//

import UIKit

final class LoadingViewItem: UICollectionViewCell {
    
    private let activeIndicator: UIActivityIndicatorView = {
        let ind = UIActivityIndicatorView()
        ind.style = .large
        ind.color = .black
        ind.translatesAutoresizingMaskIntoConstraints = false
        return ind
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(activeIndicator)
        contentView.addConstraints([
            activeIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            activeIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
        activeIndicator.startAnimating()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        activeIndicator.stopAnimating()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
