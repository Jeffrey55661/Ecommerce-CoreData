//
//  EcommerceHolder.swift
//  Ecommerce CoreData
//
//  Created by Jeffrey Chiang on 2026-02-09.
//

import SwiftUI
import CoreData
import Combine

final class EcommerceHolder: ObservableObject {

    // MARK: - UI State
    @Published var selectedCategory: Category? = nil
    @Published var searchText: String = ""

    // MARK: - Published Data
    @Published var categories: [Category] = []
    @Published var products: [Product] = []      // filtered, for the shop
    @Published var allProducts: [Product] = []   // unfiltered, for admin
    @Published var cartItems: [CartItem] = []
    @Published var orders: [Order] = []

    init(_ context: NSManagedObjectContext) {
        seedIfNeeded(context)
        refreshAll(context)
    }

    // MARK: - Refresh
    func refreshAll(_ context: NSManagedObjectContext) {
        refreshCategories(context)
        refreshProducts(context)
        refreshCart(context)
        refreshOrders(context)
    }

    func refreshCategories(_ context: NSManagedObjectContext) {
        categories = fetchCategories(context)
    }

    func refreshProducts(_ context: NSManagedObjectContext) {
        products = fetchProducts(context)
        allProducts = fetchAllProducts(context)
    }

    func refreshCart(_ context: NSManagedObjectContext) {
        cartItems = fetchCartItems(context)
    }

    func refreshOrders(_ context: NSManagedObjectContext) {
        orders = fetchOrders(context)
    }

    // MARK: - Fetchers
    func fetchCategories(_ context: NSManagedObjectContext) -> [Category] {
        do { return try context.fetch(categoriesFetch()) }
        catch { fatalError("Unresolved error \(error)") }
    }

    func fetchProducts(_ context: NSManagedObjectContext) -> [Product] {
        do { return try context.fetch(productsFetch()) }
        catch { fatalError("Unresolved error \(error)") }
    }

    func fetchAllProducts(_ context: NSManagedObjectContext) -> [Product] {
        let request = productsFetch()
        request.predicate = nil
        do { return try context.fetch(request) }
        catch { fatalError("Unresolved error \(error)") }
    }

    func fetchCartItems(_ context: NSManagedObjectContext) -> [CartItem] {
        do { return try context.fetch(cartFetch()) }
        catch { fatalError("Unresolved error \(error)") }
    }

    func fetchOrders(_ context: NSManagedObjectContext) -> [Order] {
        do { return try context.fetch(ordersFetch()) }
        catch { fatalError("Unresolved error \(error)") }
    }

    // MARK: - Fetch Requests
    func categoriesFetch() -> NSFetchRequest<Category> {
        let request = Category.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Category.name, ascending: true)]
        return request
    }

    func productsFetch() -> NSFetchRequest<Product> {
        let request = Product.fetchRequest()

        // newest first
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Product.createdAt, ascending: false),
            NSSortDescriptor(keyPath: \Product.name, ascending: true)
        ]

        request.predicate = productsPredicate()
        return request
    }

    func cartFetch() -> NSFetchRequest<CartItem> {
        let request = CartItem.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CartItem.addedAt, ascending: true)]
        return request
    }

    func ordersFetch() -> NSFetchRequest<Order> {
        let request = Order.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Order.createdAt, ascending: false)]
        return request
    }

    // MARK: - Predicates (filter + search)
    private func productsPredicate() -> NSPredicate? {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        var parts: [NSPredicate] = []

        if let category = selectedCategory {
            parts.append(NSPredicate(format: "category == %@", category))
        }

        if !trimmed.isEmpty {
            // search in name OR details (case/diacritic insensitive)
            parts.append(NSPredicate(format: "(name CONTAINS[cd] %@) OR (details CONTAINS[cd] %@)", trimmed, trimmed))
        }

        if parts.isEmpty { return nil }
        if parts.count == 1 { return parts[0] }

        return NSCompoundPredicate(andPredicateWithSubpredicates: parts)
    }

    // MARK: - Filter Controls
    func setCategory(_ category: Category?, _ context: NSManagedObjectContext) {
        selectedCategory = category
        refreshProducts(context)
    }

    func setSearch(_ text: String, _ context: NSManagedObjectContext) {
        searchText = text
        refreshProducts(context)
    }

    // MARK: - Category CRUD
    func createCategory(name: String, _ context: NSManagedObjectContext) {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return }

        let c = Category(context: context)
        c.id = UUID()
        c.name = n

        saveContext(context)
    }

    func deleteCategory(_ category: Category, _ context: NSManagedObjectContext) {
        if selectedCategory == category {
            selectedCategory = nil
        }
        context.delete(category)
        saveContext(context)
    }

    // MARK: - Product CRUD
    func createProduct(
        name: String,
        details: String,
        price: Decimal,
        imageSystemName: String,
        category: Category?,
        _ context: NSManagedObjectContext
    ) {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return }

        let p = Product(context: context)
        p.id = UUID()
        p.name = n
        p.details = details.trimmingCharacters(in: .whitespacesAndNewlines)
        p.price = NSDecimalNumber(decimal: price)
        p.imageSystemName = imageSystemName.trimmingCharacters(in: .whitespacesAndNewlines)
        p.createdAt = Date()
        p.category = category

        saveContext(context)
    }

    func updateProduct(
        product: Product,
        name: String,
        details: String,
        price: Decimal,
        imageSystemName: String,
        category: Category?,
        _ context: NSManagedObjectContext
    ) {
        product.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        product.details = details.trimmingCharacters(in: .whitespacesAndNewlines)
        product.price = NSDecimalNumber(decimal: price)
        product.imageSystemName = imageSystemName.trimmingCharacters(in: .whitespacesAndNewlines)
        product.category = category

        saveContext(context)
    }

    func deleteProduct(_ product: Product, _ context: NSManagedObjectContext) {
        context.delete(product)
        saveContext(context)
    }

    // MARK: - Cart
    func addToCart(_ product: Product, _ context: NSManagedObjectContext) {
        // If CartItem for this product exists -> increment quantity
        let request = CartItem.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "product == %@", product)

        do {
            if let existing = try context.fetch(request).first {
                existing.quantity += 1
                saveContext(context)
                return
            }
        } catch {
            fatalError("Unresolved error \(error)")
        }

        let item = CartItem(context: context)
        item.id = UUID()
        item.addedAt = Date()
        item.quantity = 1
        item.product = product

        saveContext(context)
    }

    func setCartQuantity(_ item: CartItem, quantity: Int, _ context: NSManagedObjectContext) {
        if quantity <= 0 {
            context.delete(item)
        } else {
            item.quantity = Int16(quantity)
        }
        saveContext(context)
    }

    func clearCart(_ context: NSManagedObjectContext) {
        let req = CartItem.fetchRequest()
        do {
            let items = try context.fetch(req)
            items.forEach(context.delete)
            saveContext(context)
        } catch {
            fatalError("Unresolved error \(error)")
        }
    }

    func cartTotal() -> Decimal {
        cartItems.reduce(Decimal(0)) { partial, item in
            let qty = Decimal(Int(item.quantity))
            let unitPrice: Decimal = {
                if let p = item.product?.price { // p is NSDecimalNumber
                    return p.decimalValue
                } else {
                    return Decimal(0)
                }
            }()
            return partial + (unitPrice * qty)
        }
    }

    // MARK: - Checkout
    func checkout(_ context: NSManagedObjectContext) {
        refreshCart(context) // ensure latest
        guard !cartItems.isEmpty else { return }

        let order = Order(context: context)
        order.id = UUID()
        order.createdAt = Date()

        var total: Decimal = 0

        for ci in cartItems {
            guard let p = ci.product else { continue }

            let oi = OrderItem(context: context)
            oi.id = UUID()
            oi.name = p.name ?? "Item"
            oi.unitPrice = p.price
            if oi.unitPrice == nil {
                oi.unitPrice = 0
            }
            oi.quantity = ci.quantity
            oi.order = order

            let unit: Decimal = p.price?.decimalValue ?? Decimal(0)
            total += unit * Decimal(Int(ci.quantity))
        }

        order.total = NSDecimalNumber(decimal: total)

        // clear cart
        cartItems.forEach(context.delete)

        saveContext(context)
    }

    // MARK: - Seed
    private func seedIfNeeded(_ context: NSManagedObjectContext) {
        let req = Category.fetchRequest()
        req.fetchLimit = 1
        let count = (try? context.count(for: req)) ?? 0
        guard count == 0 else { return }

        let shoes = Category(context: context)
        shoes.id = UUID()
        shoes.name = "Shoes"

        let electronics = Category(context: context)
        electronics.id = UUID()
        electronics.name = "Electronics"

        let p1 = Product(context: context)
        p1.id = UUID()
        p1.name = "Running Shoes"
        p1.details = "Lightweight daily trainer."
        p1.price = NSDecimalNumber(value: 89.99)
        p1.imageSystemName = "figure.run"
        p1.createdAt = Date()
        p1.category = shoes

        let p2 = Product(context: context)
        p2.id = UUID()
        p2.name = "Wireless Headphones"
        p2.details = "Noise isolation, long battery."
        p2.price = NSDecimalNumber(value: 129.00)
        p2.imageSystemName = "headphones"
        p2.createdAt = Date()
        p2.category = electronics

        saveContext(context)
    }

    // MARK: - Save
    func saveContext(_ context: NSManagedObjectContext) {
        do {
            try context.save()
            refreshAll(context) // always refresh
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }
}

