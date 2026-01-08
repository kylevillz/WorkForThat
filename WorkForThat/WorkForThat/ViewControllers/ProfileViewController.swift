//
//  ProfileViewController.swift
//  WorkForThat
//
//  Created by FDC.Kyle-NC-IOS on 12/9/25.
//

import UIKit

class ProfileViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var profileImageView: UIImageView!
    
    private let menuItems = ["Update Monthly Salary", "Sign Out"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.isScrollEnabled = false
        
        setupProfileImage()
    }
    
    private func setupProfileImage() {
        // Make the image view circular
        profileImageView.layer.cornerRadius = profileImageView.frame.width / 2
        profileImageView.layer.masksToBounds = true
        profileImageView.clipsToBounds = true
        
        // Add border
        profileImageView.layer.borderWidth = 3.0
        profileImageView.layer.borderColor = UIColor.white.cgColor
        
        // Set yogi image from assets
        profileImageView.image = UIImage(named: "yogi")
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.backgroundColor = UIColor(red: 0.094, green: 0.098, blue: 0.102, alpha: 1.0)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Update corner radius after layout to ensure it's circular
        profileImageView.layer.cornerRadius = profileImageView.frame.width / 2
    }
    
    // MARK: - UITableViewDataSource
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return menuItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        cell.textLabel?.text = menuItems[indexPath.row]
        
        // Different styling for different menu items
        if menuItems[indexPath.row] == "Sign Out" {
            cell.textLabel?.textColor = .systemRed
        } else {
            cell.textLabel?.textColor = .white
        }
        
        cell.textLabel?.textAlignment = .center
        cell.backgroundColor = UIColor(red: 0.094, green: 0.098, blue: 0.102, alpha: 1.0)
        cell.selectionStyle = .default
        return cell
    }
    
    // MARK: - UITableViewDelegate
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let selectedItem = menuItems[indexPath.row]
        
        if selectedItem == "Update Monthly Salary" {
            showMonthlySalaryModal()
        } else if selectedItem == "Sign Out" {
            showSignOutConfirmation()
        }
    }
    
    private func showMonthlySalaryModal() {
        let monthlyVC = MonthlySalaryViewController(
            nibName: "MonthlySalaryViewController",
            bundle: nil
        )
        
        monthlyVC.delegate = self
        monthlyVC.isFromRegistration = false // Show cancel button for update flow
        monthlyVC.modalPresentationStyle = .overFullScreen
        present(monthlyVC, animated: true)
    }
    
    private func showSignOutConfirmation() {
        let alert = UIAlertController(
            title: "Sign Out",
            message: "Are you sure you want to sign out?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Sign Out", style: .destructive) { [weak self] _ in
            self?.signOut()
        })
        
        present(alert, animated: true)
    }
    
    private func signOut() {
        Task {
            do {
                try await SupabaseManager.shared.signOut()
                await MainActor.run {
                    // Navigate back to login screen
                    if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
                        sceneDelegate.showLoginViewController()
                    }
                }
            } catch {
                await MainActor.run {
                    let alert = UIAlertController(
                        title: "Error",
                        message: "Failed to sign out: \(error.localizedDescription)",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(alert, animated: true)
                }
            }
        }
    }
}

extension ProfileViewController: OnSaveMonthlySalaryDelegate {
    func didSaveMonthlySalary(salary: Int) {
        // Dismiss the modal
        dismiss(animated: true)
        
        // Notify HomeViewController to update
        notifyHomeViewController(salary: salary)
    }
    
    private func notifyHomeViewController(salary: Int) {
        // Find HomeViewController through the tab bar controller
        if let tabBarController = tabBarController,
           let viewControllers = tabBarController.viewControllers,
           let homeVC = viewControllers.first as? HomeViewController {
            // Update HomeViewController directly
            homeVC.updateMonthlySalary(salary: salary)
        }
    }
}
