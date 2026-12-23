//
//  Helper.swift
//  Ecommerce CoreData
//
//  Created by Jeffrey Chiang on 2026-02-09.
//

import Foundation

extension Decimal {
    func asCurrency() -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = .current
        return f.string(from: self as NSDecimalNumber) ?? "\(self)"
    }
}
