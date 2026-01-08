//
//  SceneDelegate.swift
//  WorkForThat
//
//  Created by FDC.Kyle-NC-IOS on 12/9/25.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        window = UIWindow(windowScene: windowScene)
        
        // Check if user is already logged in
        Task {
            let session = await SupabaseManager.shared.currentSession
            await MainActor.run {
                if session != nil {
                    // User is logged in, show HomeViewController
                    self.showHomeViewController()
                } else {
                    // User is not logged in, show LoginViewController
                    self.showLoginViewController()
                }
                self.window?.makeKeyAndVisible()
            }
        }
    }
    
    func showHomeViewController() {
        // Create HomeViewController
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let homeVC = storyboard.instantiateViewController(withIdentifier: "HomeViewController") as! HomeViewController
        homeVC.tabBarItem = UITabBarItem(title: "Home", image: UIImage(systemName: "house.fill"), tag: 0)
        
        // Create ProfileViewController
        let profileVC = ProfileViewController(nibName: "ProfileViewController", bundle: nil)
        profileVC.tabBarItem = UITabBarItem(title: "Profile", image: UIImage(systemName: "person.fill"), tag: 1)
        
        // Create TabBarController
        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [homeVC, profileVC]
        tabBarController.tabBar.barTintColor = UIColor(red: 0.094, green: 0.098, blue: 0.102, alpha: 1.0)
        tabBarController.tabBar.tintColor = .white
        tabBarController.tabBar.unselectedItemTintColor = .lightGray
        
        window?.rootViewController = tabBarController
    }

    func showLoginViewController() {
        let loginVC = LoginViewController(
            nibName: "LoginViewController",
            bundle: nil
        )
        loginVC.delegate = self
        window?.rootViewController = loginVC
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }
}

extension SceneDelegate: LoginDelegate {
    func didLoginSuccessfully() {
        showHomeViewController()
    }
}
