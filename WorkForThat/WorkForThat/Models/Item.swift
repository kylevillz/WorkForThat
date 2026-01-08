//
//  Item.swift
//  WorkForThat
//
//  Created by FDC.Kyle-NC-IOS on 12/9/25.
//

import Foundation

struct Item {
    let id: Int?
    let name: String
    let category: String
    let price: String

    var isEmpty: Bool {
        return name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        price.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
