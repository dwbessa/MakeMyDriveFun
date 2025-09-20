//
//  RouteSearchViewController.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import UIKit
import MapKit
import CoreLocation

final class RouteSearchViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        return scroll
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let mapView: MKMapView = {
        let map = MKMapView()
        map.translatesAutoresizingMaskIntoConstraints = false
        return map
    }()
    
    private let startTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = Constants.Strings.startAddressPlaceholder
        textField.borderStyle = .roundedRect
        textField.returnKeyType = .next
        textField.autocorrectionType = .no
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let endTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = Constants.Strings.endAddressPlaceholder
        textField.borderStyle = .roundedRect
        textField.returnKeyType = .next
        textField.autocorrectionType = .no
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let departureDateLabel: UILabel = {
        let label = UILabel()
        label.text = Constants.Strings.departureDate
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let departureDatePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.translatesAutoresizingMaskIntoConstraints = false
        return picker
    }()
    
    private let returnDateLabel: UILabel = {
        let label = UILabel()
        label.text = Constants.Strings.returnDate
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let returnDatePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.translatesAutoresizingMaskIntoConstraints = false
        return picker
    }()
    
    // Container for side-by-side date pickers
    private let datePickersContainer: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private let deviationTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = Constants.Strings.maxDeviationPlaceholder
        textField.borderStyle = .roundedRect
        textField.keyboardType = .numberPad
        textField.returnKeyType = .done
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let searchButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.Strings.findFunLocations, for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = Constants.UI.cornerRadius
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private let showRouteButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Show Route Details", for: .normal)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 25
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowOpacity = 0.3
        button.layer.shadowRadius = 4
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isHidden = true
        return button
    }()
    
    private let loadingOverlay: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        view.isHidden = true
        return view
    }()
    
    private let autocompleteTableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = UIColor.systemGray6 // Light gray background
        tableView.layer.cornerRadius = 8
        tableView.layer.borderWidth = 1
        tableView.layer.borderColor = UIColor.systemGray4.cgColor
        tableView.layer.shadowColor = UIColor.black.cgColor
        tableView.layer.shadowOffset = CGSize(width: 0, height: 2)
        tableView.layer.shadowOpacity = 0.1
        tableView.layer.shadowRadius = 4
        tableView.separatorColor = UIColor.systemGray5
        tableView.isHidden = true
        tableView.keyboardDismissMode = .none // Prevent accidental keyboard dismissal
        return tableView
    }()

    // MARK: - Properties
    
    private let viewModel: RouteSearchViewModel
    private let locationService: LocationServiceProtocol
    private let storageService: RouteStorageServiceProtocol
    private var currentRoute: Route?
    private var currentSearchParameters: RouteSearchParameters?
    
    // Autocomplete properties
    private let searchCompleter = MKLocalSearchCompleter()
    private var searchResults: [MKLocalSearchCompletion] = []
    private var activeTextField: UITextField?
    private var autocompleteTableViewHeightConstraint: NSLayoutConstraint?
    private var autocompleteTableViewTopConstraint: NSLayoutConstraint?
    private var mapHeightConstraint: NSLayoutConstraint?
    
    // Address geocoding properties
    private var startCoordinate: CLLocationCoordinate2D?
    private var endCoordinate: CLLocationCoordinate2D?
    private var previewRoute: MKRoute?
    
    // MARK: - Initializer
    
    init(viewModel: RouteSearchViewModel, locationService: LocationServiceProtocol, storageService: RouteStorageServiceProtocol) {
        self.viewModel = viewModel
        self.locationService = locationService
        self.storageService = storageService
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
        setupLocationService()
        setupNavigationBar()
        setupKeyboardObservers()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeKeyboardObservers()
    }
    
    deinit {
        removeKeyboardObservers()
    }
    
    // MARK: - Setup
    
    private func setupNavigationBar() {
        // Add hamburger menu button for saved routes
        let savedRoutesButton = UIBarButtonItem(
            image: UIImage(systemName: "line.horizontal.3"),
            style: .plain,
            target: self,
            action: #selector(savedRoutesButtonTapped)
        )
        
        navigationItem.leftBarButtonItem = savedRoutesButton
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = Constants.Strings.planYourDrive
        
        // Set map delegate
        mapView.delegate = self
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        [mapView, startTextField, endTextField, deviationTextField, datePickersContainer, searchButton].forEach {
            contentView.addSubview($0)
        }
        
        // Setup date picker container
        let departureContainer = UIStackView(arrangedSubviews: [departureDateLabel, departureDatePicker])
        departureContainer.axis = .vertical
        departureContainer.spacing = 4
        departureContainer.alignment = .leading
        
        let returnContainer = UIStackView(arrangedSubviews: [returnDateLabel, returnDatePicker])
        returnContainer.axis = .vertical
        returnContainer.spacing = 4
        returnContainer.alignment = .leading
        
        datePickersContainer.addArrangedSubview(departureContainer)
        datePickersContainer.addArrangedSubview(returnContainer)
        
        view.addSubview(activityIndicator)
        view.addSubview(showRouteButton)
        view.addSubview(loadingOverlay)
        view.addSubview(autocompleteTableView)
        
        setupConstraints()
        setupActions()
        setupAutocomplete()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            mapView.topAnchor.constraint(equalTo: contentView.topAnchor),
            mapView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            startTextField.topAnchor.constraint(equalTo: mapView.bottomAnchor, constant: Constants.UI.defaultPadding),
            startTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.UI.defaultPadding),
            startTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.UI.defaultPadding),
            
            endTextField.topAnchor.constraint(equalTo: startTextField.bottomAnchor, constant: 10),
            endTextField.leadingAnchor.constraint(equalTo: startTextField.leadingAnchor),
            endTextField.trailingAnchor.constraint(equalTo: startTextField.trailingAnchor),
            
            deviationTextField.topAnchor.constraint(equalTo: endTextField.bottomAnchor, constant: Constants.UI.defaultPadding),
            deviationTextField.leadingAnchor.constraint(equalTo: startTextField.leadingAnchor),
            deviationTextField.trailingAnchor.constraint(equalTo: startTextField.trailingAnchor),
            
            datePickersContainer.topAnchor.constraint(equalTo: deviationTextField.bottomAnchor, constant: Constants.UI.defaultPadding),
            datePickersContainer.leadingAnchor.constraint(equalTo: startTextField.leadingAnchor),
            datePickersContainer.trailingAnchor.constraint(equalTo: startTextField.trailingAnchor),
            
            searchButton.topAnchor.constraint(equalTo: datePickersContainer.bottomAnchor, constant: Constants.UI.defaultPadding),
            searchButton.leadingAnchor.constraint(equalTo: startTextField.leadingAnchor),
            searchButton.trailingAnchor.constraint(equalTo: startTextField.trailingAnchor),
            searchButton.heightAnchor.constraint(equalToConstant: Constants.UI.buttonHeight),
            searchButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Constants.UI.defaultPadding),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            loadingOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            loadingOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            loadingOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            showRouteButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            showRouteButton.bottomAnchor.constraint(equalTo: startTextField.topAnchor, constant: -10),
            showRouteButton.heightAnchor.constraint(equalToConstant: 44),
            showRouteButton.widthAnchor.constraint(equalToConstant: 180),
            
            autocompleteTableView.leadingAnchor.constraint(equalTo: startTextField.leadingAnchor),
            autocompleteTableView.trailingAnchor.constraint(equalTo: startTextField.trailingAnchor),
        ])
        
        // Height constraint for autocomplete table (will be updated dynamically)
        autocompleteTableViewHeightConstraint = autocompleteTableView.heightAnchor.constraint(equalToConstant: 0)
        autocompleteTableViewHeightConstraint?.isActive = true
        
        // Top constraint for autocomplete table (will be updated based on active text field)
        autocompleteTableViewTopConstraint = autocompleteTableView.topAnchor.constraint(equalTo: endTextField.bottomAnchor, constant: 5)
        autocompleteTableViewTopConstraint?.isActive = true
        
        // Map height constraint (will be updated when showing autocomplete)
        mapHeightConstraint = mapView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: Constants.UI.mapHeightMultiplier)
        mapHeightConstraint?.isActive = true
    }
    
    private func setupActions() {
        searchButton.addTarget(self, action: #selector(searchButtonTapped), for: .touchUpInside)
        
        startTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        endTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        deviationTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        
        // Set delegates for keyboard handling
        startTextField.delegate = self
        endTextField.delegate = self
        deviationTextField.delegate = self
        
        // Configure text fields to avoid RTI input system issues
        configureTextFields()
        
        // Add toolbar for all text fields with proper constraint setup
        setupTextFieldToolbars()
        
        departureDatePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
        returnDatePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
        
        showRouteButton.addTarget(self, action: #selector(showRouteButtonTapped), for: .touchUpInside)
        
        // Remove the tap gesture that was conflicting with autocomplete
        // Instead, we'll use keyboard toolbars with Done buttons
    }
    
    private func setupAutocomplete() {
        // Setup search completer
        searchCompleter.delegate = self
        searchCompleter.resultTypes = [.address, .pointOfInterest]
        
        // Setup autocomplete table view
        autocompleteTableView.delegate = self
        autocompleteTableView.dataSource = self
        autocompleteTableView.register(UITableViewCell.self, forCellReuseIdentifier: "AutocompleteCell")
    }
    
    private func configureTextFields() {
        // Configure text fields to avoid RTI input system conflicts
        [startTextField, endTextField, deviationTextField].forEach { textField in
            textField.clearsOnInsertion = false
            textField.autocorrectionType = .no
            textField.spellCheckingType = .no
            textField.smartDashesType = .no
            textField.smartQuotesType = .no
            textField.smartInsertDeleteType = .no
        }
        
        // Configure return key types for better UX
        startTextField.returnKeyType = .next
        endTextField.returnKeyType = .next
        deviationTextField.keyboardType = .numberPad
        deviationTextField.returnKeyType = .done
    }
    
    private func setupTextFieldToolbars() {
        // Create toolbars for address fields (with Done button)
        let addressToolbar = createKeyboardToolbar()
        startTextField.inputAccessoryView = addressToolbar
        endTextField.inputAccessoryView = addressToolbar
        
        // Create toolbar for number pad (deviation field)
        let numberToolbar = createKeyboardToolbar()
        deviationTextField.inputAccessoryView = numberToolbar
    }
    
    private func createKeyboardToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.backgroundColor = .systemGray6
        
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(
            title: "Done",
            style: .done,
            target: self,
            action: #selector(dismissKeyboard)
        )
        
        toolbar.items = [flexSpace, doneButton]
        return toolbar
    }
    
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    private func removeKeyboardObservers() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        // Reduce map height when keyboard appears for any text field input
        if activeTextField == startTextField || activeTextField == endTextField || activeTextField == deviationTextField {
            adjustMapForKeyboard(show: true)
        }
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        // Restore map height when keyboard disappears
        adjustMapForKeyboard(show: false)
    }
    
    private func setupBindings() {
        // Manual binding - in a real app, you'd use Combine or similar
        // For now, we'll handle state changes manually in the actions
    }
    
    private func setupLocationService() {
        locationService.requestPermission()
        
        Task {
            do {
                let location = try await locationService.getCurrentLocation()
                await MainActor.run {
                    self.centerMapOnLocation(location)
                }
            } catch {
                // Handle location error silently or show user-friendly message
            }
        }
    }
    
    // MARK: - Actions
    
    @objc private func searchButtonTapped() {
        updateViewModelProperties()
        
        // Validate inputs
        guard !viewModel.startAddress.isEmpty else {
            showAlert(title: Constants.Strings.error, message: "Please enter a start address")
            return
        }
        
        guard !viewModel.endAddress.isEmpty else {
            showAlert(title: Constants.Strings.error, message: "Please enter an end address")
            return
        }
        
        guard !viewModel.maxDeviation.isEmpty else {
            showAlert(title: Constants.Strings.error, message: "Please enter maximum deviation")
            return
        }
        
        // Dismiss keyboard before making request
        view.endEditing(true)
        
        // Show loading state immediately
        setLoading(true)
        
        Task {
            await viewModel.searchRoute()
            await MainActor.run {
                self.updateUI(for: self.viewModel.state)
            }
        }
    }
    
    @objc private func textFieldDidChange() {
        updateViewModelProperties()
        
        // Update clear button visibility based on any field having content
        updateClearButtonVisibility()
        
        // Handle autocomplete for address fields
        if let activeField = activeTextField,
           (activeField == startTextField || activeField == endTextField),
           let query = activeField.text, !query.isEmpty {
            searchCompleter.queryFragment = query
        } else {
            hideAutocomplete()
        }
    }
    
    @objc private func dateChanged() {
        updateViewModelProperties()
        
        // Update clear button visibility when dates change
        updateClearButtonVisibility()
    }
    
    @objc private func dismissKeyboard() {
        // Safely dismiss keyboard without interfering with autocomplete
        DispatchQueue.main.async { [weak self] in
            self?.view.endEditing(true)
            self?.hideAutocomplete()
            
            // Clear active text field
            self?.activeTextField = nil
        }
    }
    
    @objc private func clearRouteButtonTapped() {
        // Clear map annotations and overlays
        mapView.removeAnnotations(mapView.annotations.filter { !($0 is MKUserLocation) })
        mapView.removeOverlays(mapView.overlays)
        
        // Clear text input fields
        startTextField.text = ""
        endTextField.text = ""
        deviationTextField.text = ""
        
        // Reset date pickers to current date
        departureDatePicker.date = Date()
        returnDatePicker.date = Date()
        
        // Clear stored coordinates and preview route
        startCoordinate = nil
        endCoordinate = nil
        previewRoute = nil
        
        // Reset to user location
        if let userLocation = mapView.userLocation.location {
            centerMapOnLocation(userLocation)
        }
        
        // Remove the clear button from the navigation bar
        navigationItem.rightBarButtonItem = nil
        
        // Clear current route data
        currentRoute = nil
        currentSearchParameters = nil
        
        // Hide the floating button
        showRouteButton.isHidden = true
        
        // Reset view model state
        viewModel.resetState()
        
        // Update view model with cleared data
        updateViewModelProperties()
        
        // Update clear button visibility (should hide it)
        updateClearButtonVisibility()
    }
    
    @objc private func savedRoutesButtonTapped() {
        let savedRoutesVC = SavedRoutesViewController(storageService: storageService)
        savedRoutesVC.delegate = self
        let navigationController = UINavigationController(rootViewController: savedRoutesVC)
        present(navigationController, animated: true)
    }
    
    @objc private func showRouteButtonTapped() {
        showCurrentRoute()
    }
    
    // MARK: - Helper Methods
    
    private func updateViewModelProperties() {
        viewModel.startAddress = startTextField.text ?? ""
        viewModel.endAddress = endTextField.text ?? ""
        viewModel.departureDate = departureDatePicker.date
        viewModel.returnDate = returnDatePicker.date
        viewModel.maxDeviation = deviationTextField.text ?? ""
    }
    
    private func updateUI(for state: RouteSearchState) {
        switch state {
        case .idle:
            setLoading(false)
            
        case .loading:
            setLoading(true)
            
        case .success(let route):
            setLoading(false)
            
            // Save current route and search parameters
            currentRoute = route
            currentSearchParameters = RouteSearchParameters(
                startAddress: viewModel.startAddress,
                endAddress: viewModel.endAddress,
                departureDate: viewModel.departureDate,
                returnDate: viewModel.returnDate,
                maxDeviation: viewModel.maxDeviation
            )
            
            // Save to persistent storage
            if let searchParams = currentSearchParameters {
                storageService.saveRoute(route, with: searchParams)
            }
            
            displayRouteOnMap(route: route)
            presentFunLocations(with: route.points)
            
            // Show the floating button for quick access to route details
            showRouteButton.isHidden = false
            
        case .error(let error):
            setLoading(false)
            showAlert(title: Constants.Strings.error, message: error.localizedDescription)
        }
    }
    
    private func setLoading(_ isLoading: Bool) {
        if isLoading {
            activityIndicator.startAnimating()
            searchButton.isEnabled = false
            searchButton.alpha = 0.6
            searchButton.setTitle("Searching...", for: .normal)
            
            // Allow user to still interact with other elements, but disable the button
            searchButton.isUserInteractionEnabled = false
            
            // Show loading overlay
            loadingOverlay.isHidden = false
        } else {
            activityIndicator.stopAnimating()
            searchButton.isEnabled = true
            searchButton.alpha = 1.0
            searchButton.setTitle(Constants.Strings.findFunLocations, for: .normal)
            searchButton.isUserInteractionEnabled = true
            
            // Hide loading overlay
            loadingOverlay.isHidden = true
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: Constants.Strings.ok, style: .default))
        present(alert, animated: true)
    }
    
    private func centerMapOnLocation(_ location: CLLocation) {
        let region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: 1000,
            longitudinalMeters: 1000
        )
        mapView.setRegion(region, animated: true)
        mapView.showsUserLocation = true
    }
    
    private func displayRouteOnMap(route: Route) {
        // Clear existing annotations and overlays
        mapView.removeAnnotations(mapView.annotations.filter { !($0 is MKUserLocation) })
        mapView.removeOverlays(mapView.overlays)
        
        // Add annotations for each fun location
        let annotations = route.points.map { point -> MKPointAnnotation in
            let annotation = MKPointAnnotation()
            annotation.coordinate = CLLocationCoordinate2D(latitude: point.latitude, longitude: point.longitude)
            annotation.title = point.name
            annotation.subtitle = "\(point.type.capitalized) - \(point.description)"
            return annotation
        }
        
        mapView.addAnnotations(annotations)
        
        // Calculate and display actual road routes between locations
        let coordinates = route.points.map { 
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) 
        }
        
        if coordinates.count > 1 {
            calculateAndDisplayRoute(for: coordinates)
        }
        
        // Adjust map region to show all points
        if !coordinates.isEmpty {
            let region = regionForCoordinates(coordinates)
            mapView.setRegion(region, animated: true)
        }
        
        // Show user location as well
        mapView.showsUserLocation = true
        
        // Update clear button visibility
        updateClearButtonVisibility()
    }
    
    private func regionForCoordinates(_ coordinates: [CLLocationCoordinate2D]) -> MKCoordinateRegion {
        guard !coordinates.isEmpty else {
            return MKCoordinateRegion()
        }
        
        var minLat = coordinates[0].latitude
        var maxLat = coordinates[0].latitude
        var minLng = coordinates[0].longitude
        var maxLng = coordinates[0].longitude
        
        for coordinate in coordinates {
            minLat = min(minLat, coordinate.latitude)
            maxLat = max(maxLat, coordinate.latitude)
            minLng = min(minLng, coordinate.longitude)
            maxLng = max(maxLng, coordinate.longitude)
        }
        
        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLng + maxLng) / 2
        )
        
        let span = MKCoordinateSpan(
            latitudeDelta: abs(maxLat - minLat) * 1.3, // Add 30% padding
            longitudeDelta: abs(maxLng - minLng) * 1.3
        )
        
        return MKCoordinateRegion(center: center, span: span)
    }
    
    private func calculateAndDisplayRoute(for coordinates: [CLLocationCoordinate2D]) {
        guard coordinates.count > 1 else { return }
        
        // Calculate routes between consecutive points
        for i in 0..<(coordinates.count - 1) {
            let startCoordinate = coordinates[i]
            let endCoordinate = coordinates[i + 1]
            
            let startPlacemark = MKPlacemark(coordinate: startCoordinate)
            let endPlacemark = MKPlacemark(coordinate: endCoordinate)
            
            let request = MKDirections.Request()
            request.source = MKMapItem(placemark: startPlacemark)
            request.destination = MKMapItem(placemark: endPlacemark)
            request.transportType = .automobile
            
            let directions = MKDirections(request: request)
            directions.calculate { [weak self] response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        // Fallback to straight line if route calculation fails
                        let polyline = MKPolyline(coordinates: [startCoordinate, endCoordinate], count: 2)
                        self?.mapView.addOverlay(polyline)
                        return
                    }
                    
                    if let route = response?.routes.first {
                        self?.mapView.addOverlay(route.polyline)
                    }
                }
            }
        }
    }
    
    private func presentFunLocations(with points: [RoutePoint]) {
        Task { @MainActor in
            let viewModel = FunLocationsViewModel(routePoints: points)
            let viewController = FunLocationsViewController(viewModel: viewModel)
            
            // Add completion handler to handle when user returns from FunLocations
            viewController.onDismiss = { [weak self] in
                // When user returns, we can show the route again if needed
                if let route = self?.currentRoute {
                    self?.displayRouteOnMap(route: route)
                }
            }
            
            let navigationController = UINavigationController(rootViewController: viewController)
            present(navigationController, animated: true)
        }
    }
    
    func showCurrentRoute() {
        if let route = currentRoute {
            presentFunLocations(with: route.points)
        }
    }
    
    private func presentSavedRoutesSelector(savedRoutes: [SavedRoute]) {
        let alertController = UIAlertController(
            title: "Saved Routes",
            message: "Select a route to view",
            preferredStyle: .actionSheet
        )
        
        for savedRoute in savedRoutes {
            let action = UIAlertAction(
                title: savedRoute.searchParameters.displayName,
                style: .default
            ) { [weak self] _ in
                self?.loadSavedRoute(savedRoute)
            }
            alertController.addAction(action)
        }
        
        // Add clear all routes option
        let clearAllAction = UIAlertAction(
            title: "Clear All Saved Routes",
            style: .destructive
        ) { [weak self] _ in
            self?.confirmClearAllRoutes()
        }
        alertController.addAction(clearAllAction)
        
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad support
        if let popover = alertController.popoverPresentationController {
            popover.barButtonItem = navigationItem.leftBarButtonItem
        }
        
        present(alertController, animated: true)
    }
    
    private func loadSavedRoute(_ savedRoute: SavedRoute) {
        // Update UI with saved search parameters
        startTextField.text = savedRoute.searchParameters.startAddress
        endTextField.text = savedRoute.searchParameters.endAddress
        departureDatePicker.date = savedRoute.searchParameters.departureDate
        returnDatePicker.date = savedRoute.searchParameters.returnDate
        deviationTextField.text = savedRoute.searchParameters.maxDeviation
        
        // Update view model
        updateViewModelProperties()
        
        // Set current route data
        currentRoute = savedRoute.route
        currentSearchParameters = savedRoute.searchParameters
        
        // Display route on map
        displayRouteOnMap(route: savedRoute.route)
        
        // Update clear button visibility
        updateClearButtonVisibility()
        
        // Show the floating button
        showRouteButton.isHidden = false
    }
    
    private func confirmClearAllRoutes() {
        let alertController = UIAlertController(
            title: "Clear All Routes",
            message: "Are you sure you want to delete all saved routes? This action cannot be undone.",
            preferredStyle: .alert
        )
        
        let clearAction = UIAlertAction(title: "Clear All", style: .destructive) { [weak self] _ in
            self?.storageService.clearAllRoutes()
            self?.showAlert(title: "Success", message: "All saved routes have been cleared.")
        }
        
        alertController.addAction(clearAction)
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alertController, animated: true)
    }
    
    // MARK: - Autocomplete Methods
    
    private func updateAutocompletePosition() {
        // Remove existing constraint
        autocompleteTableViewTopConstraint?.isActive = false
        
        // Set new constraint based on active text field
        if activeTextField == startTextField {
            autocompleteTableViewTopConstraint = autocompleteTableView.topAnchor.constraint(equalTo: startTextField.bottomAnchor, constant: 5)
        } else if activeTextField == endTextField {
            autocompleteTableViewTopConstraint = autocompleteTableView.topAnchor.constraint(equalTo: endTextField.bottomAnchor, constant: 5)
        }
        
        autocompleteTableViewTopConstraint?.isActive = true
    }
    
    private func showAutocomplete() {
        updateAutocompletePosition()
        autocompleteTableView.isHidden = false
        let maxHeight: CGFloat = min(150, CGFloat(searchResults.count * 44)) // Reduced max height
        autocompleteTableViewHeightConstraint?.constant = maxHeight
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
    
    private func hideAutocomplete() {
        autocompleteTableView.isHidden = true
        autocompleteTableViewHeightConstraint?.constant = 0
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
    
    private func adjustMapForKeyboard(show: Bool) {
        if show {
            // Reduce map height to 25% when keyboard is shown for address fields
            mapHeightConstraint?.isActive = false
            mapHeightConstraint = mapView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.25)
            mapHeightConstraint?.isActive = true
        } else {
            // Restore original map height
            mapHeightConstraint?.isActive = false
            mapHeightConstraint = mapView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: Constants.UI.mapHeightMultiplier)
            mapHeightConstraint?.isActive = true
        }
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
    
    // MARK: - Address Geocoding Methods
    
    private func geocodeAddress(_ address: String, for textField: UITextField) {
        let geocoder = CLGeocoder()
        
        geocoder.geocodeAddressString(address) { [weak self] placemarks, error in
            DispatchQueue.main.async {
                guard let self = self,
                      let placemark = placemarks?.first,
                      let location = placemark.location else {
                    return
                }
                
                let coordinate = location.coordinate
                
                if textField == self.startTextField {
                    self.startCoordinate = coordinate
                    self.updateMapWithStartPin(coordinate)
                } else if textField == self.endTextField {
                    self.endCoordinate = coordinate
                    self.updateMapWithBothAddresses()
                }
            }
        }
    }
    
    private func updateMapWithStartPin(_ coordinate: CLLocationCoordinate2D) {
        // Clear existing preview elements
        clearPreviewElements()
        
        // Add start pin
        let startAnnotation = MKPointAnnotation()
        startAnnotation.coordinate = coordinate
        startAnnotation.title = "Start"
        startAnnotation.subtitle = startTextField.text
        mapView.addAnnotation(startAnnotation)
        
        // Center map on start location
        let region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 2000,
            longitudinalMeters: 2000
        )
        mapView.setRegion(region, animated: true)
    }
    
    private func updateMapWithBothAddresses() {
        guard let startCoord = startCoordinate,
              let endCoord = endCoordinate else { return }
        
        // Clear existing preview elements
        clearPreviewElements()
        
        // Add both pins
        let startAnnotation = MKPointAnnotation()
        startAnnotation.coordinate = startCoord
        startAnnotation.title = "Start"
        startAnnotation.subtitle = startTextField.text
        
        let endAnnotation = MKPointAnnotation()
        endAnnotation.coordinate = endCoord
        endAnnotation.title = "End"
        endAnnotation.subtitle = endTextField.text
        
        mapView.addAnnotations([startAnnotation, endAnnotation])
        
        // Calculate and show route preview
        calculatePreviewRoute(from: startCoord, to: endCoord)
    }
    
    private func calculatePreviewRoute(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D) {
        let startPlacemark = MKPlacemark(coordinate: start)
        let endPlacemark = MKPlacemark(coordinate: end)
        
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: startPlacemark)
        request.destination = MKMapItem(placemark: endPlacemark)
        request.transportType = .automobile
        
        let directions = MKDirections(request: request)
        directions.calculate { [weak self] response, error in
            DispatchQueue.main.async {
                guard let self = self,
                      let route = response?.routes.first else { return }
                
                self.previewRoute = route
                self.mapView.addOverlay(route.polyline)
                
                // Adjust map to show the entire route
                let rect = route.polyline.boundingMapRect
                let region = MKCoordinateRegion(rect)
                let adjustedRegion = self.mapView.regionThatFits(region)
                self.mapView.setRegion(adjustedRegion, animated: true)
            }
        }
    }
    
    private func clearPreviewElements() {
        // Remove preview annotations (keep user location)
        let annotationsToRemove = mapView.annotations.filter { annotation in
            if annotation is MKUserLocation { return false }
            // Keep fun location annotations if they exist (from route search results)
            if let title = annotation.title, let titleText = title,
               !titleText.contains("Start") && !titleText.contains("End") && currentRoute != nil {
                return false
            }
            return true
        }
        mapView.removeAnnotations(annotationsToRemove)
        
        // Remove preview route overlay (keep fun location routes if they exist)
        let overlaysToRemove = mapView.overlays.filter { overlay in
            if let polyline = overlay as? MKPolyline {
                // If we have a current route displayed, keep those overlays
                return currentRoute == nil
            }
            return true
        }
        mapView.removeOverlays(overlaysToRemove)
    }
    
    // MARK: - Clear Button Management
    
    private func updateClearButtonVisibility() {
        let hasAnyContent = hasAnyFieldContent()
        
        if hasAnyContent {
            // Show clear button if any field has content
            if navigationItem.rightBarButtonItem == nil {
                let clearButton = UIBarButtonItem(
                    title: "Clear",
                    style: .plain,
                    target: self,
                    action: #selector(clearRouteButtonTapped)
                )
                navigationItem.rightBarButtonItem = clearButton
            }
        } else {
            // Hide clear button if no fields have content
            navigationItem.rightBarButtonItem = nil
        }
    }
    
    private func hasAnyFieldContent() -> Bool {
        // Check if any field has content
        let hasStartAddress = !(startTextField.text?.isEmpty ?? true)
        let hasEndAddress = !(endTextField.text?.isEmpty ?? true)
        let hasDeviation = !(deviationTextField.text?.isEmpty ?? true)
        
        // Check if dates are different from today (indicating user changed them)
        let today = Date()
        let calendar = Calendar.current
        let isDepartureChanged = !calendar.isDate(departureDatePicker.date, inSameDayAs: today)
        let isReturnChanged = !calendar.isDate(returnDatePicker.date, inSameDayAs: today)
        
        return hasStartAddress || hasEndAddress || hasDeviation || isDepartureChanged || isReturnChanged
    }
}

// MARK: - UITextFieldDelegate

extension RouteSearchViewController: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        activeTextField = textField
        
        // Update autocomplete position based on active text field
        updateAutocompletePosition()
        
        // Show autocomplete for address fields if they have text
        if (textField == startTextField || textField == endTextField),
           let text = textField.text, !text.isEmpty {
            searchCompleter.queryFragment = text
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == startTextField {
            endTextField.becomeFirstResponder()
        } else if textField == endTextField {
            deviationTextField.becomeFirstResponder()
        } else {
            // For deviation field (number pad), we use the toolbar Done button
            textField.resignFirstResponder()
        }
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        updateViewModelProperties()
        hideAutocomplete()
        
        // Update clear button visibility when text field editing ends
        updateClearButtonVisibility()
        
        if textField == activeTextField {
            activeTextField = nil
        }
        
        // Geocode address when user finishes editing
        if textField == startTextField || textField == endTextField,
           let address = textField.text, !address.isEmpty {
            geocodeAddress(address, for: textField)
        }
        
        // Restore map size when done editing any text field
        if textField == startTextField || textField == endTextField || textField == deviationTextField {
            adjustMapForKeyboard(show: false)
        }
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        return true
    }
}

// MARK: - MKMapViewDelegate

extension RouteSearchViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if let polyline = overlay as? MKPolyline {
            let renderer = MKPolylineRenderer(polyline: polyline)
            
            // Different styling for preview route vs fun location routes
            if let previewRoute = previewRoute, polyline == previewRoute.polyline {
                // Preview route styling (lighter, dashed)
                renderer.strokeColor = .systemBlue.withAlphaComponent(0.7)
                renderer.lineWidth = 4.0
                renderer.lineDashPattern = [10, 5] // Dashed line for preview
            } else {
                // Fun location route styling (solid, prominent)
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 5.0
            }
            
            renderer.lineCap = .round
            renderer.lineJoin = .round
            return renderer
        }
        return MKOverlayRenderer(overlay: overlay)
    }
    
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        // Don't customize user location annotation
        if annotation is MKUserLocation {
            return nil
        }
        
        let identifier = "LocationAnnotation"
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
        
        if annotationView == nil {
            annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            annotationView?.canShowCallout = true
            
            // Add info button to annotation
            let infoButton = UIButton(type: .detailDisclosure)
            annotationView?.rightCalloutAccessoryView = infoButton
        } else {
            annotationView?.annotation = annotation
        }
        
        // Customize marker based on annotation type
        if let markerView = annotationView as? MKMarkerAnnotationView {
            if let title = annotation.title, let titleText = title {
                switch titleText {
                case "Start":
                    markerView.markerTintColor = .systemGreen
                    markerView.glyphImage = UIImage(systemName: "figure.walk.departure")
                case "End":
                    markerView.markerTintColor = .systemRed
                    markerView.glyphImage = UIImage(systemName: "flag.checkered")
                default:
                    // Fun location markers (from route search results)
                    if let subtitle = annotation.subtitle, let type = subtitle {
                        switch type.lowercased() {
                        case let str where str.contains("historical"):
                            markerView.markerTintColor = .systemBrown
                        case let str where str.contains("natural"):
                            markerView.markerTintColor = .systemGreen
                        case let str where str.contains("gastronomic"):
                            markerView.markerTintColor = .systemOrange
                        case let str where str.contains("cultural"):
                            markerView.markerTintColor = .systemPurple
                        default:
                            markerView.markerTintColor = .systemBlue
                        }
                    }
                }
            }
        }
        
        return annotationView
    }
    
    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
        if let annotation = view.annotation {
            let alert = UIAlertController(
                title: annotation.title ?? "Location",
                message: annotation.subtitle ?? "No description available",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}

// MARK: - SavedRoutesViewControllerDelegate

extension RouteSearchViewController: SavedRoutesViewControllerDelegate {
    func didSelectSavedRoute(_ savedRoute: SavedRoute) {
        loadSavedRoute(savedRoute)
    }
}

// MARK: - UITableViewDataSource

extension RouteSearchViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return searchResults.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AutocompleteCell", for: indexPath)
        let completion = searchResults[indexPath.row]
        
        // Clear any existing layers
        cell.layer.sublayers?.removeAll { $0.backgroundColor == UIColor.systemBlue.cgColor }
        
        cell.textLabel?.text = completion.title
        cell.detailTextLabel?.text = completion.subtitle
        cell.textLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        cell.detailTextLabel?.font = UIFont.systemFont(ofSize: 13)
        cell.detailTextLabel?.textColor = .secondaryLabel
        cell.backgroundColor = UIColor.systemGray6
        cell.selectionStyle = .default
        
        // Add a subtle left border for visual distinction
        let leftBorder = CALayer()
        leftBorder.backgroundColor = UIColor.systemBlue.cgColor
        leftBorder.frame = CGRect(x: 0, y: 0, width: 3, height: 44)
        cell.layer.addSublayer(leftBorder)
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension RouteSearchViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard indexPath.row < searchResults.count else { return }
        
        let completion = searchResults[indexPath.row]
        let selectedText = completion.title
        
        // Update the active text field with selected completion
        if let activeField = activeTextField {
            activeField.text = selectedText
            updateViewModelProperties()
            
            // Trigger textFieldDidChange to update the view model
            textFieldDidChange()
            
            // Geocode the selected address and update map
            geocodeAddress(selectedText, for: activeField)
        }
        
        hideAutocomplete()
        
        // Move to next field or dismiss keyboard
        if activeTextField == startTextField {
            endTextField.becomeFirstResponder()
        } else {
            activeTextField?.resignFirstResponder()
        }
    }
}

// MARK: - MKLocalSearchCompleterDelegate

extension RouteSearchViewController: MKLocalSearchCompleterDelegate {
    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        searchResults = completer.results
        
        DispatchQueue.main.async {
            self.autocompleteTableView.reloadData()
            
            if !self.searchResults.isEmpty && self.activeTextField != nil {
                self.showAutocomplete()
            } else {
                self.hideAutocomplete()
            }
        }
    }
    
    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        hideAutocomplete()
    }
}
