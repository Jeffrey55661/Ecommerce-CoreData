//
//  OrdersView.swift
//  Ecommerce CoreData
//
//  Created by Jeffrey Chiang on 2026-02-09.
//

// MARK: - ORDERS

import SwiftUI
import CoreData

struct OrdersView: View {
    @Environment(\.managedObjectContext) private var context
    @EnvironmentObject private var holder: EcommerceHolder

    var body: some View {
        List {
            ForEach(holder.orders) { o in
                NavigationLink {
                    OrderDetailView(order: o)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(o.createdAt ?? Date(), style: .date).font(.headline)
                        Text((o.total?.decimalValue ?? 0).asCurrency()).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Orders")
        .onAppear { holder.refreshOrders(context) }
    }
}

struct OrderDetailView: View {
    @ObservedObject var order: Order

    var body: some View {
        let items = (order.items as? Set<OrderItem>)?.sorted {
            ($0.name ?? "") < ($1.name ?? "")
        } ?? []

        List {
            Section("Summary") {
                HStack {
                    Text("Total")
                    Spacer()
                    Text((order.total?.decimalValue ?? 0).asCurrency())
                }
                HStack {
                    Text("Date")
                    Spacer()
                    Text(order.createdAt ?? Date(), style: .date)
                }
            }

            Section("Items") {
                ForEach(items) { i in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(i.name ?? "Item")
                            Text((i.unitPrice?.decimalValue ?? 0).asCurrency())
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("x\(i.quantity)")
                            .monospacedDigit()
                    }
                }
            }
        }
        .navigationTitle("Order")
    }
}


#Preview {
    OrdersView()
}
