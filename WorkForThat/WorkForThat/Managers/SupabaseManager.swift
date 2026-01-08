//
//  SupabaseManager.swift
//  WorkForThat
//
//  Created by FDC.Kyle-NC-IOS on 12/9/25.
//

import Foundation
import Supabase

class SupabaseManager {
    static let shared = SupabaseManager()
    
    let client: SupabaseClient
    
    private init() {
        let projectURL = URL(string: "Project_url")!
        let anonKey = "anon_key"
        
        client = SupabaseClient(supabaseURL: projectURL, supabaseKey: anonKey)
    }
    
    var currentSession: Session? {
        get async {
            do {
                return try await client.auth.session
            } catch {
                return nil
            }
        }
    }
    
    func signIn(email: String, password: String) async throws -> Session {
        let response = try await client.auth.signIn(email: email, password: password)
        return response
    }
    
    func signUp(email: String, password: String) async throws -> Session {
        let response = try await client.auth.signUp(email: email, password: password)
        guard let session = response.session else {
            throw NSError(
                domain: "SupabaseError", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Registration successful but no session returned. Please check your email to confirm your account."]
            )
        }
        
        // Insert into your Users table
        try await client
            .from("Users_Table")
            .insert([
                "auth_uid": session.user.id.uuidString,
                "email": email
            ])
            .execute()

        return session
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
    }
}

extension SupabaseManager {
    func addMonthlySalary(_ salary: Int) async throws {
        guard let session = try await currentSession else {
            throw NSError(domain: "SupabaseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
        }
        
        let userId = session.user.id
        do {
            // Try updating with the user's auth_uid
            let response = try await client
                .from("Users_Table")
                .update(["monthly_salary": salary])
                .eq("auth_uid", value: userId)
                .execute()
            
            print("Update response: \(response)")
        } catch {
            print("Error updating monthly_salary: \(error.localizedDescription)")
            print("Full error: \(error)")
            throw error
        }
    }
    
    func getMonthlySalary() async throws -> Int? {
        guard let session = try await currentSession else {
            throw NSError(domain: "SupabaseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
        }
        
        let userId = session.user.id
        
        do {
            let response: [MonthlySalaryResponse] = try await client
                .from("Users_Table")
                .select("monthly_salary")
                .eq("auth_uid", value: userId)
                .execute()
                .value
            
            // Return the first result's monthly_salary if it exists and is not null
            if let firstResult = response.first, let salary = firstResult.monthly_salary {
                return salary
            }
            
            return nil
        } catch {
            print("Error reading monthly_salary: \(error.localizedDescription)")
            print("Full error: \(error)")
            throw error
        }
    }
    
    func addItem(itemName: String, wantOrNeed: String, itemCost: Int, calendarDate: String) async throws {
        guard let session = try await currentSession else {
            throw NSError(domain: "SupabaseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
        }
        
        let userId = session.user.id
        
        do {
            let itemData = ItemData(
                auth_uid: userId.uuidString,
                item_name: itemName,
                want_or_need: wantOrNeed,
                item_cost: itemCost,
                calendar_date: calendarDate
            )
            
            let response = try await client
                .from("Items")
                .insert(itemData)
                .execute()
            
            print("Item inserted successfully: \(response)")
        } catch {
            print("Error inserting item: \(error.localizedDescription)")
            print("Full error: \(error)")
            throw error
        }
    }
    
    func getItems(calendarDate: String) async throws -> [ItemResponse] {
        guard let session = try await currentSession else {
            throw NSError(domain: "SupabaseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
        }
        
        let userId = session.user.id
        
        do {
            let response: [ItemResponse] = try await client
                .from("Items")
                .select("id, item_name, want_or_need, item_cost")
                .eq("auth_uid", value: userId.uuidString)
                .eq("calendar_date", value: calendarDate)
                .execute()
                .value
            
            return response
        } catch {
            print("Error fetching items: \(error.localizedDescription)")
            print("Full error: \(error)")
            throw error
        }
    }
    
    func getItemsForMonth(year: Int, month: Int) async throws -> [ItemResponse] {
        guard let session = try await currentSession else {
            throw NSError(domain: "SupabaseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
        }
        
        let userId = session.user.id
        
        do {
            // Format month with leading zero if needed
            let monthString = String(format: "%02d", month)
            
            // Create date range for the month (e.g., 2025-12-01 to 2025-12-31)
            let startDate = String(format: "%d-%@-01", year, monthString)
            
            // Get last day of month
            let calendar = Calendar.current
            let dateComponents = DateComponents(year: year, month: month)
            if let date = calendar.date(from: dateComponents),
               let range = calendar.range(of: .day, in: .month, for: date),
               let lastDay = range.last {
                let endDate = String(format: "%d-%@-%02d", year, monthString, lastDay)
                
                let response: [ItemResponse] = try await client
                    .from("Items")
                    .select("id, item_name, want_or_need, item_cost")
                    .eq("auth_uid", value: userId.uuidString)
                    .gte("calendar_date", value: startDate)
                    .lte("calendar_date", value: endDate)
                    .execute()
                    .value
                
                return response
            }
            
            return []
        } catch {
            print("Error fetching items for month: \(error.localizedDescription)")
            print("Full error: \(error)")
            throw error
        }
    }
    
    func updateItem(itemId: Int, itemName: String, wantOrNeed: String, itemCost: Int) async throws {
        guard let session = try await currentSession else {
            throw NSError(domain: "SupabaseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
        }
        
        do {
            let updateData = UpdateItemData(
                item_name: itemName,
                want_or_need: wantOrNeed,
                item_cost: itemCost
            )
            
            let response = try await client
                .from("Items")
                .update(updateData)
                .eq("id", value: itemId)
                .execute()
            
            print("Item updated successfully: \(response)")
        } catch {
            print("Error updating item: \(error.localizedDescription)")
            print("Full error: \(error)")
            throw error
        }
    }
    
    func deleteItem(itemId: Int) async throws {
        guard let session = try await currentSession else {
            throw NSError(domain: "SupabaseError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
        }
        
        do {
            let response = try await client
                .from("Items")
                .delete()
                .eq("id", value: itemId)
                .execute()
            
            print("Item deleted successfully: \(response)")
        } catch {
            print("Error deleting item: \(error.localizedDescription)")
            print("Full error: \(error)")
            throw error
        }
    }
}

// Helper struct to decode the response
struct MonthlySalaryResponse: Codable {
    let monthly_salary: Int?
}

// Helper struct for inserting items
struct ItemData: Codable {
    let auth_uid: String
    let item_name: String
    let want_or_need: String
    let item_cost: Int
    let calendar_date: String
}

// Helper struct for fetching items
struct ItemResponse: Codable {
    let id: Int?
    let item_name: String
    let want_or_need: String
    let item_cost: Int
}

// Helper struct for updating items
struct UpdateItemData: Codable {
    let item_name: String
    let want_or_need: String
    let item_cost: Int
}
