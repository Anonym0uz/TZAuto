//
//  NewsViewController.swift
//  TZAuto
//
//  Created by Alexander Orlov on 17.06.2026.
//

import UIKit
import Combine
import SafariServices

final class NewsViewController: UIViewController {
    private var viewModel: NewsViewModel
    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()
    private var cancellables = Set<AnyCancellable>()
    private lazy var dataSource = makeDataSource()
    
    private let loadingView: UIView = {
        let view = UIView()
        view.alpha = 1
        let indicator = UIActivityIndicatorView()
        indicator.color = .black
        indicator.style = .large
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.startAnimating()
        view.addSubview(indicator)
        view.addConstraints([
            indicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        return view
    }()
    
    init(_ viewModel: NewsViewModel = .init()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        observeValues()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        collectionView.register(NewsViewItem.self,
                                forCellWithReuseIdentifier: String(describing: NewsViewItem.self))
        collectionView.register(LoadingViewItem.self,
                                forCellWithReuseIdentifier: String(describing: LoadingViewItem.self))
        collectionView.delegate = self
        collectionView.dataSource = dataSource
        view.addSubview(loadingView)
        loadingView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
        view.addConstraints([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            loadingView.topAnchor.constraint(equalTo: view.topAnchor),
            loadingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        view.bringSubviewToFront(loadingView)
        Task {
            try await self.viewModel.getData()
        }
    }
}

extension NewsViewController: UICollectionViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let position = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let frameHeight = scrollView.frame.size.height
        
        if position > (contentHeight - frameHeight - 50) {
            if !viewModel.isFetching && !viewModel.isLoading {
                print("fetch")
                var snapshot = dataSource.snapshot()
                snapshot.appendItems([.loading], toSection: .main)
                dataSource.apply(snapshot, animatingDifferences: true)
                Task {
                    try await viewModel.loadNextList()
                }
            } else {
                print("not fetch")
            }
        }
    }
}

extension NewsViewController: UICollectionViewDataSourcePrefetching {
    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
        
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        print("row clicke")
        if let cell = collectionView.cellForItem(at: indexPath) as? NewsViewItem {
            if let object = cell.getModel(),
                let fullUrl = object.fullURL,
                let url = URL(string: fullUrl) {
                let safariVC = SFSafariViewController(url: url)
                navigationController?.present(safariVC, animated: true, completion: nil)
            }
        }
    }
}
// MARK: Logic
extension NewsViewController {
    func makeDataSource() -> UICollectionViewDiffableDataSource<NewsSection, NewsItem> {
        let dataSource = UICollectionViewDiffableDataSource<NewsSection, NewsItem>(collectionView: collectionView) { collectionView, indexPath, itemIdentifier in
            switch itemIdentifier {
            case .news(let object):
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: String(describing: NewsViewItem.self), for: indexPath) as? NewsViewItem
                cell?.updateModel(object)
                return cell
            case .loading:
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: String(describing: LoadingViewItem.self), for: indexPath) as? LoadingViewItem
                return cell
            }
        }
        return dataSource
    }
    
    func snapshot(_ animate: Bool = true, items: [News]) {
        var oldSnapshot = dataSource.snapshot()
        if oldSnapshot.itemIdentifiers.contains(.loading) {
            oldSnapshot.deleteItems([.loading])
        }
        
        var snapshot = NSDiffableDataSourceSnapshot<NewsSection, NewsItem>()
        snapshot.appendSections([.main])
        snapshot.appendItems(items.map({ NewsItem.news($0) }), toSection: .main)
        dataSource.apply(snapshot,
                         animatingDifferences: animate)
    }
    
    func makeLayout() -> UICollectionViewCompositionalLayout {
        return {
            let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.5), heightDimension: .fractionalHeight(1))
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            
            let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .fractionalWidth(0.5))
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
            group.interItemSpacing = .fixed(10)
            
            let section = NSCollectionLayoutSection(group: group)
            section.contentInsets = .init(top: 10, leading: 10, bottom: 10, trailing: 10)
            section.interGroupSpacing = 10
            return UICollectionViewCompositionalLayout(section: section)
        }()
    }
    
    func observeValues() {
        viewModel.$isLoading.sink { loading in
            print(loading)
            if loading {
                self.loadingView.alpha = 1
            } else {
                self.loadingView.alpha = 0
            }
        }
        .store(in: &cancellables)
        viewModel.$newsObject.sink { object in
            self.snapshot(items: object?.news ?? [])
        }
        .store(in: &cancellables)
    }
}

@available(iOS 17.0, *)
#Preview {
    NewsViewController()
}
