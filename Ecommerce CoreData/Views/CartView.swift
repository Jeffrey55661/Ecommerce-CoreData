//
//  CartView.swift
//  Ecommerce CoreData
//
//  Created by Jeffrey Chiang on 2026-02-09.
//

// MARK: - CART (list + qty stepper + checkout)

import SwiftUI
import CoreData

struct CartView: View {
    @Environment(\.managedObjectContext) private var context
    @EnvironmentObject private var holder: EcommerceHolder

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                if holder.cartItems.isEmpty {
                    ContentUnavailableView("Cart is empty", systemImage: "cart")
                        .padding(.top, 40)
                } else {
                    List {
                        ForEach(holder.cartItems) { item in
                            CartRow(item: item)
                        }
                        .onDelete(perform: delete)
                    }
                    .listStyle(.insetGrouped)

                    summaryBar
                }
            }
            .navigationTitle("Cart")
            .toolbar {
                if !holder.cartItems.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear") { holder.clearCart(context) }
                    }
                }
            }
            .onAppear { holder.refreshCart(context) }
        }
    }

    private var summaryBar: some View {
        let total = holder.cartTotal()
        return VStack(spacing: 10) {
            HStack {
                Text("Total").font(.headline)
                Spacer()
                Text(total.asCurrency()).font(.headline)
            }

            Button {
                holder.checkout(context)
            } label: {
                Text("Checkout")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func delete(at offsets: IndexSet) {
        // delete items in core data
        offsets.map { holder.cartItems[$0] }.forEach { context.delete($0) }
        holder.saveContext(context)
    }
}

struct CartRow: View {
    @Environment(\.managedObjectContext) private var context
    @EnvironmentObject private var holder: EcommerceHolder

    @ObservedObject var item: CartItem

    var body: some View {
        let name = item.product?.name ?? "Item"
        let unit = item.product?.price?.decimalValue ?? 0

        HStack(spacing: 12) {
            Image(systemName: item.product?.imageSystemName ?? "shippingbox")
                .font(.system(size: 22, weight: .semibold))
                .frame(width: 34)

            VStack(alignment: .leading, spacing: 4) {
                Text(name).font(.headline).lineLimit(1)
                Text(unit.asCurrency()).foregroundStyle(.secondary)
            }

            Spacer()

            Stepper(value: Binding(
                get: { Int(item.quantity) },
                set: { holder.setCartQuantity(item, quantity: $0, context) }
            ), in: 0...99) {
                Text("\(item.quantity)")
                    .monospacedDigit()
            }
            
        }
        .padding(.vertical, 4)
    }
}


#Preview {
    CartView()
}
