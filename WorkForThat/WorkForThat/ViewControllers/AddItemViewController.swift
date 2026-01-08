//
//  AddItemViewController.swift
//  WorkForThat
//
//  Created by FDC.Kyle-NC-IOS on 12/9/25.
//

import UIKit

protocol AddItemDelegate: AnyObject {
    func addItem(item: Item)
    func updateItem(item: Item, at index: Int)
}

class AddItemViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource, UITextFieldDelegate {

    @IBOutlet weak var itemTextField: UITextField!
    @IBOutlet weak var categoryTextField: UITextField!
    @IBOutlet weak var itemPriceTextField: UITextField!
    @IBOutlet weak var addButton: UIButton!
    
    weak var delegate: AddItemDelegate?
    
    var editMode: Bool = false
    var editingItem: Item?
    var editingIndex: Int = 0
    var calendarDate: String = ""
    
    private let categories = ["Want", "Need"]
    private var selectedCategory: String = "Want"
    private var categoryPickerView: UIPickerView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        if editMode, let item = editingItem {
            // Update navigation title
            navigationItem.title = "Edit Item"
            
            // Update button title
            addButton?.setTitle("Update", for: .normal)
            
            // Populate fields with existing item data
            itemTextField.text = item.name
            selectedCategory = item.category
            categoryTextField.text = item.category
            itemPriceTextField.text = item.price
            
            // Set picker to selected category
            if let categoryIndex = categories.firstIndex(of: item.category) {
                categoryPickerView.selectRow(categoryIndex, inComponent: 0, animated: false)
            }
        }
    }
    
    private func setupUI() {
        // Set text field placeholders
        itemTextField.placeholder = "Item name"
        categoryTextField.placeholder = "Select category"
        itemPriceTextField.placeholder = "0"
        
        // Set text colors for dark theme
        itemTextField.textColor = .white
        categoryTextField.textColor = .white
        itemPriceTextField.textColor = .white
        
        // Set placeholder text colors
        itemTextField.attributedPlaceholder = NSAttributedString(
            string: "Item name",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray]
        )
        categoryTextField.attributedPlaceholder = NSAttributedString(
            string: "Select category",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray]
        )
        itemPriceTextField.attributedPlaceholder = NSAttributedString(
            string: "0",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray]
        )
        
        // Setup category picker
        setupCategoryPicker()
        
        // Make category field non-editable (only picker selection)
        categoryTextField.isUserInteractionEnabled = true
        categoryTextField.tintColor = .clear // Hide cursor
        
        // Setup price field for integers only
        itemPriceTextField.keyboardType = .numberPad
        itemPriceTextField.delegate = self
    }
    
    private func setupCategoryPicker() {
        categoryPickerView = UIPickerView()
        categoryPickerView.delegate = self
        categoryPickerView.dataSource = self
        categoryPickerView.backgroundColor = UIColor(red: 0.094, green: 0.098, blue: 0.102, alpha: 1.0)
        
        // Create toolbar for picker
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.barTintColor = UIColor(red: 0.094, green: 0.098, blue: 0.102, alpha: 1.0)
        toolbar.tintColor = .white
        
        let doneButton = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(donePicker))
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        toolbar.setItems([flexSpace, doneButton], animated: false)
        
        categoryTextField.inputView = categoryPickerView
        categoryTextField.inputAccessoryView = toolbar
        categoryTextField.text = selectedCategory
    }
    
    @objc private func donePicker() {
        categoryTextField.text = selectedCategory
        categoryTextField.resignFirstResponder()
    }
    
    // MARK: - UIPickerViewDataSource
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return categories.count
    }
    
    // MARK: - UIPickerViewDelegate
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return categories[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedCategory = categories[row]
        categoryTextField.text = selectedCategory
    }
    
    func pickerView(_ pickerView: UIPickerView, attributedTitleForRow row: Int, forComponent component: Int) -> NSAttributedString? {
        return NSAttributedString(
            string: categories[row],
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.white]
        )
    }
    
    // MARK: - UITextFieldDelegate
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Prevent typing in category field (only picker selection)
        if textField == categoryTextField {
            return false
        }
        
        // Only allow integers for price field
        if textField == itemPriceTextField {
            let allowedCharacters = CharacterSet.decimalDigits
            let characterSet = CharacterSet(charactersIn: string)
            return allowedCharacters.isSuperset(of: characterSet)
        }
        return true
    }

    @IBAction func onTapCloseBtn(_ sender: Any) {
        dismiss(animated: true)
    }

    @IBAction func onTapAddBtn(_ sender: Any) {
        guard let itemName = itemTextField.text, !itemName.isEmpty,
              let priceText = itemPriceTextField.text, !priceText.isEmpty,
              let itemCost = Int(priceText) else {
            let alert = UIAlertController(
                title: "Error",
                message: "Please fill all fields",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        let newItem: Item = .init(
            id: nil,
            name: itemName,
            category: selectedCategory,
            price: priceText
        )
        
        // Show loading state
        let button = sender as? UIButton
        let originalTitle = button?.title(for: .normal)
        button?.isEnabled = false
        button?.setTitle(editMode ? "Updating..." : "Adding...", for: .normal)
        
        Task {
            do {
                if editMode, let itemId = editingItem?.id {
                    // Update existing item in Supabase
                    try await SupabaseManager.shared.updateItem(
                        itemId: itemId,
                        itemName: itemName,
                        wantOrNeed: selectedCategory,
                        itemCost: itemCost
                    )
                    
                    await MainActor.run {
                        // Notify delegate and dismiss
                        let updatedItem = Item(
                            id: itemId,
                            name: itemName,
                            category: selectedCategory,
                            price: priceText
                        )
                        self.delegate?.updateItem(item: updatedItem, at: self.editingIndex)
                        self.dismiss(animated: true)
                    }
                } else {
                    // Insert new item into Supabase
                    try await SupabaseManager.shared.addItem(
                        itemName: itemName,
                        wantOrNeed: selectedCategory,
                        itemCost: itemCost,
                        calendarDate: calendarDate
                    )
                    
                    await MainActor.run {
                        // Notify delegate and dismiss
                        self.delegate?.addItem(item: newItem)
                        self.dismiss(animated: true)
                    }
                }
            } catch {
                await MainActor.run {
                    // Restore button state
                    button?.isEnabled = true
                    button?.setTitle(originalTitle, for: .normal)
                    
                    // Show error alert
                    let alert = UIAlertController(
                        title: "Error",
                        message: "Failed to \(editMode ? "update" : "add") item: \(error.localizedDescription)",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(alert, animated: true)
                }
            }
        }
    }
}
