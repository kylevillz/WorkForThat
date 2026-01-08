//
//  ViewController.swift
//  WorkForThat
//
//  Created by FDC.Kyle-NC-IOS on 12/9/25.
//

import UIKit

class HomeViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var monthlySalaryLabel: UILabel!
    @IBOutlet private weak var dailyRateLabel: UILabel!
    @IBOutlet private weak var remainingMonthlyRateLabel: UILabel!
    @IBOutlet private weak var remainingDailyRateLabel: UILabel!
    @IBOutlet private weak var totalHrsSpentLabel: UILabel!
    @IBOutlet private weak var youJustWastedLabel: UILabel!
    @IBOutlet private weak var totalHrsSpent: UILabel!

    @IBOutlet private weak var calendarDate: UILabel!
    @IBOutlet private weak var lessThanIcon: UIImageView!
    @IBOutlet private weak var greaterThanIcon: UIImageView!

    private var items: [Item] = []
    private var monthlyItems: [Item] = [] // All items for the current month
    private var monthlySalary: Int = 0
    private var dailyRate: Double = 0.0
    private var currentDate: Date = Date()

    override func viewDidLoad() {
        super.viewDidLoad()

        let nib: UINib = .init(nibName: "CustomTableViewCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "CustomTableViewCell")

        tableView.delegate = self
        tableView.dataSource = self
        
        setupDateNavigation()
        setupLongPressGesture()
        setupCalendarDateTap()
        updateDateLabel()
        loadItemsForCurrentDate()
        
        Task { @MainActor in
            do {
                // Load monthly salary
                if let salary = try await SupabaseManager.shared.getMonthlySalary() {
                    print("Monthly salary: \(salary)")
                    didSaveMonthlySalary(salary: salary)
                } else {
                    showMonthlySalaryModal()
                }
                
            } catch {
                print("Failed to fetch monthly salary: \(error)")
            }
        }
    }
    
    private func setupDateNavigation() {
        // Add tap gesture recognizers to icons
        let lessThanTap = UITapGestureRecognizer(target: self, action: #selector(onTapLessThan))
        lessThanIcon.isUserInteractionEnabled = true
        lessThanIcon.addGestureRecognizer(lessThanTap)
        
        let greaterThanTap = UITapGestureRecognizer(target: self, action: #selector(onTapGreaterThan))
        greaterThanIcon.isUserInteractionEnabled = true
        greaterThanIcon.addGestureRecognizer(greaterThanTap)
    }
    
    private func setupCalendarDateTap() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(onTapCalendarDate))
        calendarDate.isUserInteractionEnabled = true
        calendarDate.addGestureRecognizer(tap)
    }
    
    @objc private func onTapCalendarDate() {
        showDatePicker()
    }
    
    private func showDatePicker() {
        let alert = UIAlertController(title: "Select Date", message: nil, preferredStyle: .actionSheet)
        
        // Create date picker
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .date
        datePicker.date = currentDate
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        
        // Add date picker to alert's view
        alert.view.addSubview(datePicker)
        
        // Set up constraints - position date picker with enough space for buttons
        NSLayoutConstraint.activate([
            datePicker.topAnchor.constraint(equalTo: alert.view.topAnchor, constant: 60),
            datePicker.leadingAnchor.constraint(equalTo: alert.view.leadingAnchor, constant: 20),
            datePicker.trailingAnchor.constraint(equalTo: alert.view.trailingAnchor, constant: -20),
            datePicker.heightAnchor.constraint(equalToConstant: 200)
        ])
        
        // Set minimum height for alert view to accommodate date picker and buttons
        let heightConstraint = NSLayoutConstraint(
            item: alert.view!,
            attribute: .height,
            relatedBy: .equal,
            toItem: nil,
            attribute: .notAnAttribute,
            multiplier: 1,
            constant: 350
        )
        alert.view.addConstraint(heightConstraint)
        
        // Add actions
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Select", style: .default) { [weak self] _ in
            self?.currentDate = datePicker.date
            self?.updateDateLabel()
            self?.loadItemsForCurrentDate()
            self?.reloadMonthlyItemsIfNeeded()
        })
        
        present(alert, animated: true)
    }
    
    private func setupLongPressGesture() {
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        longPress.minimumPressDuration = 0.5
        tableView.addGestureRecognizer(longPress)
    }
    
    @objc private func handleLongPress(_ gestureRecognizer: UILongPressGestureRecognizer) {
        guard gestureRecognizer.state == .began else { return }
        
        let point = gestureRecognizer.location(in: tableView)
        guard let indexPath = tableView.indexPathForRow(at: point) else { return }
        
        let item = items[indexPath.row]
        
        // Show delete confirmation alert
        let alert = UIAlertController(
            title: "Delete Item",
            message: "Are you sure you want to delete '\(item.name)'?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.deleteItem(at: indexPath)
        })
        
        present(alert, animated: true)
    }
    
    private func deleteItem(at indexPath: IndexPath) {
        let item = items[indexPath.row]
        
        guard let itemId = item.id else {
            // If no ID, just remove from local array
            items.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .fade)
            updateRemainingRates()
            return
        }
        
        Task { @MainActor in
            do {
                // Delete from Supabase
                try await SupabaseManager.shared.deleteItem(itemId: itemId)
                
                // Remove from local arrays
                items.remove(at: indexPath.row)
                monthlyItems.removeAll { $0.id == itemId }
                
                // Reload monthly items to ensure consistency
                let calendar = Calendar.current
                let year = calendar.component(.year, from: currentDate)
                let month = calendar.component(.month, from: currentDate)
                let monthlyItemResponses = try await SupabaseManager.shared.getItemsForMonth(year: year, month: month)
                monthlyItems = monthlyItemResponses.map { response in
                    Item(
                        id: response.id,
                        name: response.item_name,
                        category: response.want_or_need,
                        price: String(response.item_cost)
                    )
                }
                
                // Update UI
                tableView.deleteRows(at: [indexPath], with: .fade)
                updateRemainingRates()
            } catch {
                print("Failed to delete item: \(error)")
                // Show error alert
                let alert = UIAlertController(
                    title: "Error",
                    message: "Failed to delete item: \(error.localizedDescription)",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
            }
        }
    }
    
    private func updateDateLabel() {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        calendarDate.text = formatter.string(from: currentDate)
    }
    
    private func formatDateForDatabase(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    private func loadItemsForCurrentDate() {
        Task { @MainActor in
            do {
                let dateString = formatDateForDatabase(currentDate)
                let itemResponses = try await SupabaseManager.shared.getItems(calendarDate: dateString)
                items = itemResponses.map { response in
                    Item(
                        id: response.id,
                        name: response.item_name,
                        category: response.want_or_need,
                        price: String(response.item_cost)
                    )
                }
                .sorted { item1, item2 in
                    // Sort by ID in descending order (newest first)
                    // Handle nil IDs by putting them at the end
                    guard let id1 = item1.id, let id2 = item2.id else {
                        return item1.id != nil
                    }
                    return id1 > id2
                }
                
                // Load all items for the current month
                let calendar = Calendar.current
                let year = calendar.component(.year, from: currentDate)
                let month = calendar.component(.month, from: currentDate)
                let monthlyItemResponses = try await SupabaseManager.shared.getItemsForMonth(year: year, month: month)
                monthlyItems = monthlyItemResponses.map { response in
                    Item(
                        id: response.id,
                        name: response.item_name,
                        category: response.want_or_need,
                        price: String(response.item_cost)
                    )
                }
                
                tableView.reloadData()
                updateRemainingRates()
            } catch {
                print("Failed to fetch items: \(error)")
            }
        }
    }
    
    @objc private func onTapLessThan() {
        // Go to previous date
        if let previousDate = Calendar.current.date(byAdding: .day, value: -1, to: currentDate) {
            currentDate = previousDate
            updateDateLabel()
            loadItemsForCurrentDate()
            // Reload monthly items if month changed
            reloadMonthlyItemsIfNeeded()
        }
    }
    
    @objc private func onTapGreaterThan() {
        // Go to next date
        if let nextDate = Calendar.current.date(byAdding: .day, value: 1, to: currentDate) {
            currentDate = nextDate
            updateDateLabel()
            loadItemsForCurrentDate()
            // Reload monthly items if month changed
            reloadMonthlyItemsIfNeeded()
        }
    }
    
    private func reloadMonthlyItemsIfNeeded() {
        Task { @MainActor in
            do {
                let calendar = Calendar.current
                let year = calendar.component(.year, from: currentDate)
                let month = calendar.component(.month, from: currentDate)
                let monthlyItemResponses = try await SupabaseManager.shared.getItemsForMonth(year: year, month: month)
                monthlyItems = monthlyItemResponses.map { response in
                    Item(
                        id: response.id,
                        name: response.item_name,
                        category: response.want_or_need,
                        price: String(response.item_cost)
                    )
                }
                updateRemainingRates()
            } catch {
                print("Failed to reload monthly items: \(error)")
            }
        }
    }
    
    private func showMonthlySalaryModal() {
        let monthlyVC: MonthlySalaryViewController = .init(
            nibName: "MonthlySalaryViewController",
            bundle: nil
        )

        monthlyVC.delegate = self
        monthlyVC.isFromRegistration = true // No cancel button for registration flow
        monthlyVC.modalPresentationStyle = .overFullScreen

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.present(monthlyVC, animated: true)
        }
    }

    @IBAction func onTapAddBtn(_ sender: Any) {
        let addItemVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "AddItemViewController") as! AddItemViewController
        addItemVC.modalPresentationStyle = .fullScreen
        addItemVC.delegate = self
        addItemVC.calendarDate = formatDateForDatabase(currentDate)
        present(addItemVC, animated: true)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "CustomTableViewCell",
            for: indexPath
        ) as! CustomTableViewCell

        let item = items[indexPath.row]
        let price = Double(item.price) ?? 0

        let fraction = price / dailyRate
        let hrsGone = 8 * fraction
        let hrsGoneRounded = round(hrsGone * 100) / 100

        cell.itemLabel.text = item.name
        cell.categoryLabel.text = item.category
        cell.priceLabel.text = "-\(item.price)"
        cell.hrsSpent.text = "/ -\(hrsGoneRounded)hrs"

        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = items[indexPath.row]
        showEditItemViewController(for: item, at: indexPath.row)
    }
    
    private func showEditItemViewController(for item: Item, at index: Int) {
        let editItemVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "AddItemViewController") as! AddItemViewController
        editItemVC.modalPresentationStyle = .fullScreen
        editItemVC.delegate = self
        editItemVC.editMode = true
        editItemVC.editingItem = item
        editItemVC.editingIndex = index
        present(editItemVC, animated: true)
    }
}

extension HomeViewController: AddItemDelegate {
    func addItem(item: Item) {
        // Reload items from database to get proper IDs
        Task { @MainActor in
            do {
                let dateString = formatDateForDatabase(currentDate)
                let itemResponses = try await SupabaseManager.shared.getItems(calendarDate: dateString)
                items = itemResponses.map { response in
                    Item(
                        id: response.id,
                        name: response.item_name,
                        category: response.want_or_need,
                        price: String(response.item_cost)
                    )
                }
                .sorted { item1, item2 in
                    // Sort by ID in descending order (newest first)
                    // Handle nil IDs by putting them at the end
                    guard let id1 = item1.id, let id2 = item2.id else {
                        return item1.id != nil
                    }
                    return id1 > id2
                }
                
                // Reload monthly items
                let calendar = Calendar.current
                let year = calendar.component(.year, from: currentDate)
                let month = calendar.component(.month, from: currentDate)
                let monthlyItemResponses = try await SupabaseManager.shared.getItemsForMonth(year: year, month: month)
                monthlyItems = monthlyItemResponses.map { response in
                    Item(
                        id: response.id,
                        name: response.item_name,
                        category: response.want_or_need,
                        price: String(response.item_cost)
                    )
                }
                
                tableView.reloadData()
                updateRemainingRates()
            } catch {
                print("Failed to reload items: \(error)")
                // Fallback: add item without ID
                items.append(item)
                monthlyItems.append(item)
                tableView.reloadData()
                updateRemainingRates()
            }
        }
    }
    
    func updateItem(item: Item, at index: Int) {
        items[index] = item
        // Reload monthly items to update monthly calculations
        Task { @MainActor in
            do {
                let calendar = Calendar.current
                let year = calendar.component(.year, from: currentDate)
                let month = calendar.component(.month, from: currentDate)
                let monthlyItemResponses = try await SupabaseManager.shared.getItemsForMonth(year: year, month: month)
                monthlyItems = monthlyItemResponses.map { response in
                    Item(
                        id: response.id,
                        name: response.item_name,
                        category: response.want_or_need,
                        price: String(response.item_cost)
                    )
                }
                tableView.reloadData()
                updateRemainingRates()
            } catch {
                print("Failed to reload monthly items: \(error)")
                // Fallback: update local items
                if let monthlyIndex = monthlyItems.firstIndex(where: { $0.id == item.id }) {
                    monthlyItems[monthlyIndex] = item
                }
                tableView.reloadData()
                updateRemainingRates()
            }
        }
    }
}

extension HomeViewController: OnSaveMonthlySalaryDelegate {
    func didSaveMonthlySalary(salary: Int) {
        updateMonthlySalary(salary: salary)
    }
    
    func updateMonthlySalary(salary: Int) {
        monthlySalary = salary
        monthlySalaryLabel.text = salary.description

        dailyRate = Double(monthlySalary / 30)
        dailyRateLabel.text = String(dailyRate)
        
        updateRemainingRates()
    }
    
    private func updateRemainingRates() {
        // Calculate total spent for current day
        let totalSpent = items.reduce(0.0) { total, item in
            total + (Double(item.price) ?? 0.0)
        }
        
        // Calculate total spent for the entire month
        let totalMonthlySpent = monthlyItems.reduce(0.0) { total, item in
            total + (Double(item.price) ?? 0.0)
        }
        
        // Calculate remaining monthly salary (based on all spending in the month)
        let remainingMonthly = Double(monthlySalary) - totalMonthlySpent
        remainingMonthlyRateLabel.text = String(format: "%.2f", remainingMonthly)
        
        // Calculate remaining daily rate (based on current day spending)
        let remainingDaily = dailyRate - totalSpent
        remainingDailyRateLabel.text = String(format: "%.2f", remainingDaily)
        
        // Calculate total hours spent
        guard dailyRate > 0 else {
            totalHrsSpentLabel.isHidden = true
            youJustWastedLabel.isHidden = true
            totalHrsSpent.isHidden = true
            return
        }
        
        let totalHrsSpentValue = items.reduce(0.0) { total, item in
            let price = Double(item.price) ?? 0.0
            let fraction = price / dailyRate
            let hrsGone = 8 * fraction
            return total + hrsGone
        }
        let totalHrsRounded = round(totalHrsSpentValue * 100) / 100
        
        // Hide labels if hours is zero or nil
        if totalHrsRounded == 0 || totalHrsSpentValue == 0 {
            totalHrsSpentLabel.isHidden = true
            youJustWastedLabel.isHidden = true
            totalHrsSpent.isHidden = true
        } else {
            totalHrsSpentLabel.isHidden = false
            youJustWastedLabel.isHidden = false
            totalHrsSpent.isHidden = false

            totalHrsSpentLabel.text = String(format: "%.2f", totalHrsRounded)

            // Convert hours to days (work days: 8 hours = 1 day)
            let daysWasted = totalHrsSpentValue / 8.0
            let daysRounded = round(daysWasted * 100) / 100
            youJustWastedLabel.text = String(format: "You Just Wasted %.2f Days Of Hard Work", daysRounded)
        }
    }
}

