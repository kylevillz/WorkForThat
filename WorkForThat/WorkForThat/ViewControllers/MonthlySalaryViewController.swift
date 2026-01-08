//
//  MonthlySalaryViewController.swift
//  WorkForThat
//
//  Created by FDC.Kyle-NC-IOS on 12/11/25.
//

import UIKit

protocol OnSaveMonthlySalaryDelegate: AnyObject {
    func didSaveMonthlySalary(salary: Int)
}

class MonthlySalaryViewController: UIViewController {

    @IBOutlet weak var monthlySalaryTextField: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    
    weak var delegate: OnSaveMonthlySalaryDelegate?
    var isFromRegistration: Bool = false // If true, hide cancel button
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        // Setup background with semi-transparent overlay
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        // Setup container view
        containerView.backgroundColor = UIColor(red: 0.094, green: 0.098, blue: 0.102, alpha: 1.0)
        containerView.layer.cornerRadius = 16
        containerView.layer.masksToBounds = true
        
        // Setup title label
        titleLabel.text = "What is your monthly salary?"
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        
        // Setup text field
        monthlySalaryTextField.backgroundColor = UIColor(red: 0.094, green: 0.098, blue: 0.102, alpha: 1.0)
        monthlySalaryTextField.textColor = .white
        monthlySalaryTextField.placeholder = "Enter amount"
        monthlySalaryTextField.keyboardType = .numberPad
        monthlySalaryTextField.layer.borderColor = UIColor.lightGray.cgColor
        monthlySalaryTextField.layer.borderWidth = 1.0
        monthlySalaryTextField.layer.cornerRadius = 8
        monthlySalaryTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 0))
        monthlySalaryTextField.leftViewMode = .always
        
        // Set placeholder color
        monthlySalaryTextField.attributedPlaceholder = NSAttributedString(
            string: "Enter amount",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray]
        )
        
        // Setup save button
        saveButton.backgroundColor = .systemBlue
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 8
        saveButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        
        // Setup cancel button
        cancelButton.backgroundColor = UIColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1.0)
        cancelButton.setTitleColor(.white, for: .normal)
        cancelButton.layer.cornerRadius = 8
        cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        
        // Hide cancel button if from registration and center save button
        if isFromRegistration {
            cancelButton.isHidden = true
            // Center the save button when cancel is hidden
            centerSaveButton()
        } else {
            cancelButton.isHidden = false
        }
    }
    
    private func centerSaveButton() {
        // Remove existing leading constraint and center the save button
        saveButton.removeFromSuperview()
        containerView.addSubview(saveButton)
        
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            saveButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            saveButton.topAnchor.constraint(equalTo: monthlySalaryTextField.bottomAnchor, constant: 26),
            saveButton.widthAnchor.constraint(equalToConstant: 100),
            saveButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    @IBAction func onTapSaveButton(_ sender: Any) {
        Task { @MainActor in
            guard let delegate = delegate else { return }
            
            let salary = Int(monthlySalaryTextField.text ?? "0") ?? 0
            guard salary > 0 else {
                showErrorAlert(message: "Please enter a valid salary amount")
                return
            }
            
            // Show loading state
            saveButton.isEnabled = false
            saveButton.setTitle("Saving...", for: .normal)
            
            do {
                // Wait for the update to complete
                try await SupabaseManager.shared.addMonthlySalary(salary)
                
                // Notify delegate
                delegate.didSaveMonthlySalary(salary: salary)
                
                // Dismiss view
                dismiss(animated: true)
            } catch {
                print("Failed to update monthly_salary: \(error)")
                saveButton.isEnabled = true
                saveButton.setTitle("Save", for: .normal)
                showErrorAlert(message: "Failed to update salary: \(error.localizedDescription)")
            }
        }
    }
    
    @IBAction func onTapCancelButton(_ sender: Any) {
        dismiss(animated: true)
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
