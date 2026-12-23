//
//  AdminView.swift
//  Ecommerce CoreData
//
//  Created by Jeffrey Chiang on 2026-02-09.
//

// MARK: - ADMIN (Categories + Add/Edit Products + Orders)

import SwiftUI
import CoreData

struct AdminView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Manage Categories") { CategoriesView() }
                NavigationLink("Add Product") { AddProductView() }
                NavigationLink("Manage Products") { ManageProductsView() }
                NavigationLink("Orders") { OrdersView() }
            }
            .navigationTitle("Admin")
        }
    }
}

struct CategoriesView: View {
    @Environment(\.managedObjectContext) private var context
    @EnvironmentObject private var holder: EcommerceHolder

    @State private var name: String = ""

    var body: some View {
        List {
            Section("Create") {
                TextField("Category name", text: $name)
                Button("Add") {
                    holder.createCategory(name: name, context)
                    name = ""
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            Section("Existing") {
                ForEach(holder.categories) { c in
                    Text(c.name ?? "Category")
                }
                .onDelete(perform: delete)
            }
        }
        .navigationTitle("Categories")
        .onAppear { holder.refreshCategories(context) }
    }

    private func delete(at offsets: IndexSet) {
        offsets.map { holder.categories[$0] }.forEach { holder.deleteCategory($0, context) }
    }
}

struct AddProductView: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var holder: EcommerceHolder

    @State private var name = ""
    @State private var details = ""
    @State private var priceText = ""
    @State private var imageSystemName = "shippingbox"
    @State private var selectedCategory: Category?

    var body: some View {
        Form {
            Section("Product") {
                TextField("Name", text: $name)
                TextField("Details", text: $details)
                TextField("Price", text: $priceText)
                    .keyboardType(.decimalPad)
                TextField("SF Symbol", text: $imageSystemName)
                    .textInputAutocapitalization(.never)
            }

            Section("Category") {
                Picker("Category", selection: $selectedCategory) {
                    Text("None").tag(Category?.none)
                    ForEach(holder.categories) { c in
                        Text(c.name ?? "Category").tag(Category?.some(c))
                    }
                }
            }

            Button("Create") {
                guard let price = Decimal(string: normalized(priceText)) else { return }
                holder.createProduct(
                    name: name,
                    details: details,
                    price: price,
                    imageSystemName: imageSystemName,
                    category: selectedCategory,
                    context
                )
                dismiss()
            }
            .disabled(!canCreate)
        }
        .navigationTitle("Add Product")
        .onAppear {
            holder.refreshCategories(context)
            selectedCategory = holder.categories.first
        }
    }

    private var canCreate: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        Decimal(string: normalized(priceText)) != nil
    }

    private func normalized(_ s: String) -> String {
        s.replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct ManageProductsView: View {
    @Environment(\.managedObjectContext) private var context
    @EnvironmentObject private var holder: EcommerceHolder

    var body: some View {
        List {
            ForEach(holder.allProducts) { p in
                NavigationLink {
                    EditProductView(product: p)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(p.name ?? "Product").font(.headline)
                        Text((p.price?.decimalValue ?? 0).asCurrency()).foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete(perform: delete)
        }
        .navigationTitle("Products")
        .onAppear { holder.refreshProducts(context) }
    }

    private func delete(at offsets: IndexSet) {
        offsets.map { holder.allProducts[$0] }.forEach { holder.deleteProduct($0, context) }
    }
}

struct EditProductView: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var holder: EcommerceHolder

    @ObservedObject var product: Product

    @State private var name = ""
    @State private var details = ""
    @State private var priceText = ""
    @State private var imageSystemName = ""
    @State private var selectedCategory: Category?

    var body: some View {
        Form {
            Section("Product") {
                TextField("Name", text: $name)
                TextField("Details", text: $details)
                TextField("Price", text: $priceText)
                    .keyboardType(.decimalPad)
                TextField("SF Symbol", text: $imageSystemName)
            }

            Section("Category") {
                Picker("Category", selection: $selectedCategory) {
                    Text("None").tag(Category?.none)
                    ForEach(holder.categories) { c in
                        Text(c.name ?? "Category").tag(Category?.some(c))
                    }
                }
            }

            Section {
                Button("Save") {
                    guard let price = Decimal(string: normalized(priceText)) else { return }
                    holder.updateProduct(
                        product: product,
                        name: name,
                        details: details,
                        price: price,
                        imageSystemName: imageSystemName,
                        category: selectedCategory,
                        context
                    )
                    dismiss()
                }

                Button("Delete Product", role: .destructive) {
                    holder.deleteProduct(product, context)
                    dismiss()
                }
            }
        }
        .navigationTitle("Edit Product")
        .onAppear {
            holder.refreshCategories(context)

            name = product.name ?? ""
            details = product.details ?? ""
            priceText = "\(product.price?.decimalValue ?? 0)"
            imageSystemName = product.imageSystemName ?? "shippingbox"
            selectedCategory = product.category
        }
    }

    private func normalized(_ s: String) -> String {
        s.replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}


#Preview {
    AdminView()
}
