//
//  RegistrationViewController.swift
//  WorkForThat
//
//  Created by FDC.Kyle-NC-IOS on 12/9/25.
//

import UIKit

protocol RegistrationDelegate: AnyObject {
    func didRegisterSuccessfully()
}

class RegistrationViewController: UIViewController {
    
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var registerButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    
    weak var delegate: RegistrationDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        passwordTextField.isSecureTextEntry = true
        confirmPasswordTextField.isSecureTextEntry = true
        emailTextField.placeholder = "Email"
        passwordTextField.placeholder = "Password"
        confirmPasswordTextField.placeholder = "Confirm Password"
        emailTextField.keyboardType = .emailAddress
        emailTextField.autocapitalizationType = .none
    }
    
    @IBAction func onTapRegisterButton(_ sender: Any) {
        guard let email = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty,
              let confirmPassword = confirmPasswordTextField.text, !confirmPassword.isEmpty else {
            showAlert(title: "Error", message: "Please fill in all fields")
            return
        }
        
        guard password == confirmPassword else {
            showAlert(title: "Error", message: "Passwords do not match")
            return
        }
        
        guard isValidEmail(email) else {
            showAlert(title: "Error", message: "Please enter a valid email address")
            return
        }
        
        guard password.count >= 6 else {
            showAlert(title: "Error", message: "Password must be at least 6 characters long")
            return
        }
        
        registerButton.isEnabled = false
        registerButton.setTitle("Registering...", for: .normal)
        
        Task {
            do {
                _ = try await SupabaseManager.shared.signUp(email: email, password: password)
                await MainActor.run {
                    self.registerButton.isEnabled = true
                    self.registerButton.setTitle("Register", for: .normal)
                    self.delegate?.didRegisterSuccessfully()
                }
            } catch {
                await MainActor.run {
                    self.registerButton.isEnabled = true
                    self.registerButton.setTitle("Register", for: .normal)
                    self.showAlert(title: "Registration Failed", message: error.localizedDescription)
                }
            }
        }
    }
    
    @IBAction func onTapCancelButton(_ sender: Any) {
        dismiss(animated: true)
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
