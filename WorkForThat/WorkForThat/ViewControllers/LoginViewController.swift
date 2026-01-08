//
//  LoginViewController.swift
//  WorkForThat
//
//  Created by FDC.Kyle-NC-IOS on 12/9/25.
//

import UIKit

protocol LoginDelegate: AnyObject {
    func didLoginSuccessfully()
}

class LoginViewController: UIViewController {
    
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet weak var registerButton: UIButton!
    
    weak var delegate: LoginDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        passwordTextField.isSecureTextEntry = true
        emailTextField.placeholder = "Email"
        passwordTextField.placeholder = "Password"
        emailTextField.keyboardType = .emailAddress
        emailTextField.autocapitalizationType = .none
    }
    
    @IBAction func onTapLoginButton(_ sender: Any) {
        guard let email = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty else {
            showAlert(title: "Error", message: "Please fill in all fields")
            return
        }
        
        loginButton.isEnabled = false
        loginButton.setTitle("Logging in...", for: .normal)
        
        Task {
            do {
                _ = try await SupabaseManager.shared.signIn(email: email, password: password)
                await MainActor.run {
                    self.loginButton.isEnabled = true
                    self.loginButton.setTitle("Login", for: .normal)
                    self.delegate?.didLoginSuccessfully()
                }
            } catch {
                await MainActor.run {
                    self.loginButton.isEnabled = true
                    self.loginButton.setTitle("Login", for: .normal)
                    self.showAlert(title: "Login Failed", message: error.localizedDescription)
                }
            }
        }
    }
    
    @IBAction func onTapRegisterButton(_ sender: Any) {
        let registrationVC = RegistrationViewController(
            nibName: "RegistrationViewController",
            bundle: nil
        )
        registrationVC.delegate = self
        registrationVC.modalPresentationStyle = .fullScreen
        present(registrationVC, animated: true)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension LoginViewController: RegistrationDelegate {
    func didRegisterSuccessfully() {
        dismiss(animated: true) {
            self.delegate?.didLoginSuccessfully()
        }
    }
}
