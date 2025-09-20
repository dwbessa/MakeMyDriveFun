//
//  KeyboardToolbar.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 15/07/25.
//

import UIKit

final class KeyboardToolbar: UIToolbar {
    
    // MARK: - Properties
    
    private var doneHandler: (() -> Void)?
    
    // MARK: - Initializers
    
    init(doneHandler: @escaping () -> Void) {
        self.doneHandler = doneHandler
        super.init(frame: .zero)
        setupToolbar()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupToolbar()
    }
    
    // MARK: - Setup
    
    private func setupToolbar() {
        // Set proper frame to avoid constraint issues
        let toolbarHeight: CGFloat = 44
        frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: toolbarHeight)
        
        // Configure appearance
        barStyle = .default
        isTranslucent = true
        backgroundColor = .systemBackground
        
        // Create done button
        let doneButton = UIBarButtonItem(
            title: "Done",
            style: .done,
            target: self,
            action: #selector(doneButtonTapped)
        )
        
        // Create flexible space
        let flexSpace = UIBarButtonItem(
            barButtonSystemItem: .flexibleSpace,
            target: nil,
            action: nil
        )
        
        // Set items
        setItems([flexSpace, doneButton], animated: false)
        
        // Ensure proper sizing
        sizeToFit()
    }
    
    // MARK: - Actions
    
    @objc private func doneButtonTapped() {
        // Perform the action on the main thread with a slight delay to ensure proper cleanup
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.doneHandler?()
        }
    }
    
    // MARK: - Layout
    
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let superSize = super.sizeThatFits(size)
        // Ensure minimum width to avoid constraint conflicts
        return CGSize(width: max(superSize.width, 320), height: superSize.height)
    }
    
    override var intrinsicContentSize: CGSize {
        let superSize = super.intrinsicContentSize
        // Ensure minimum width to avoid constraint conflicts
        return CGSize(width: max(superSize.width, 320), height: superSize.height)
    }
}
