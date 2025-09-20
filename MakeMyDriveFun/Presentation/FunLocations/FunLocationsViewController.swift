//
//  FunLocationsViewController.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import UIKit

final class FunLocationsViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let tableView: UITableView = {
        let table = UITableView()
        table.translatesAutoresizingMaskIntoConstraints = false
        table.register(FunLocationCell.self, forCellReuseIdentifier: FunLocationCell.identifier)
        return table
    }()
    
    // MARK: - Properties
    
    private let viewModel: FunLocationsViewModel
    var onDismiss: (() -> Void)?
    
    // MARK: - Initializer
    
    init(viewModel: FunLocationsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = Constants.Strings.funLocationsOnRoute
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .done,
            target: self,
            action: #selector(doneButtonTapped)
        )
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    private func setupBindings() {
        // Manual binding - in a real app, you'd use Combine or similar
        // For now, data is passed in during initialization
    }
    
    // MARK: - Actions
    
    @objc private func doneButtonTapped() {
        dismiss(animated: true) {
            self.onDismiss?()
        }
    }
    
    // MARK: - Helper Methods
    
    private func reloadData() {
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource

extension FunLocationsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.routePoints.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: FunLocationCell.identifier,
            for: indexPath
        ) as? FunLocationCell else {
            return UITableViewCell()
        }
        
        let point = viewModel.routePoints[indexPath.row]
        cell.configure(with: point)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension FunLocationsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        viewModel.selectPoint(at: indexPath.row)
        
        // You could add functionality here, like showing the point on a map
        let point = viewModel.routePoints[indexPath.row]
    }
}

// MARK: - Custom Cell

final class FunLocationCell: UITableViewCell {
    static let identifier = "FunLocationCell"
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let typeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .systemBlue
        label.backgroundColor = .systemBlue.withAlphaComponent(0.1)
        label.layer.cornerRadius = 4
        label.clipsToBounds = true
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        [titleLabel, subtitleLabel, typeLabel].forEach {
            contentView.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.defaultPadding),
            titleLabel.trailingAnchor.constraint(equalTo: typeLabel.leadingAnchor, constant: -8),
            
            typeLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            typeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.defaultPadding),
            typeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),
            typeLabel.heightAnchor.constraint(equalToConstant: 24),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.defaultPadding),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.defaultPadding),
            subtitleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with point: RoutePoint) {
        titleLabel.text = point.name
        subtitleLabel.text = point.description
        typeLabel.text = point.type.capitalized
    }
}
