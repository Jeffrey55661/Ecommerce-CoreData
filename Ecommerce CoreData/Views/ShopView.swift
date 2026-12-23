//
//  ShopView.swift
//  Ecommerce CoreData
//
//  Created by Jeffrey Chiang on 2026-02-09.
//


// MARK: - SHOP (Category bar + Search + Grid)
import SwiftUI
import CoreData

struct ShopView: View {
    @Environment(\.managedObjectContext) private var context
    @EnvironmentObject private var holder: EcommerceHolder
    
    
    @State private var showAddedToast = false
    @State private var addedProductName: String = ""
    
    @State private var searchDraft: String = ""
    
    private let cols = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                
                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search products...", text: $searchDraft)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                .padding(12)
                .background(.secondary.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal)
                .onChange(of: searchDraft) { _, newValue in
                    holder.setSearch(newValue, context)
                }
                
                // Category bar
                categoryBar
                
                // Grid
                ScrollView {
                    LazyVGrid(columns: cols, spacing: 12) {
                        ForEach(holder.products) { p in
                            ProductCard(product: p) {
                                holder.addToCart(p, context)
                                showAdded(product: p)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)
                }
                //                // ✅ Toast overlay
                //                if showAddedToast {
                //                    AddedToast(text: toastText)
                //                        .transition(.move(edge: .top).combined(with: .opacity))
                //                        .zIndex(1)
                //                }
            }
            .navigationTitle("Products")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        OrdersView()
                    } label: {
                        Image(systemName: "receipt")
                    }
                }
            }
            .onAppear {
                holder.refreshAll(context)
                searchDraft = holder.searchText
            }
            .safeAreaInset(edge: .bottom) {
                if showAddedToast {
                    AddedSnackbar(text: toastText)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                }
            }
            .animation(.easeOut(duration: 0.2), value: showAddedToast)
        }
    }
    
    private var toastText: String {
        addedProductName.isEmpty ? "Added to cart" : "\(addedProductName) added"
    }
    
    private func showAdded(product: Product) {
        addedProductName = product.name ?? ""
        withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
            showAddedToast = true
        }
        
        // Hide after 1.0s
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeOut(duration: 0.2)) {
                showAddedToast = false
            }
        }
    }
    
    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                
                Button {
                    holder.setCategory(nil, context)
                } label: {
                    Text("All")
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            holder.selectedCategory == nil
                            ? Color.primary.opacity(0.12)
                            : Color.clear
                        )
                        .clipShape(Capsule())
                }
                
                ForEach(holder.categories) { c in
                    Button {
                        holder.setCategory(c, context)
                    } label: {
                        Text(c.name ?? "Category")
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                holder.selectedCategory == c
                                ? Color.primary.opacity(0.12)
                                : Color.clear
                            )
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct ProductCard: View {
    let product: Product
    let onAdd: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.secondary.opacity(0.12))
                    .frame(height: 110)
                
                Image(systemName: product.imageSystemName ?? "shippingbox")
                    .font(.system(size: 34, weight: .semibold))
            }
            
            Text(product.name ?? "Product")
                .font(.headline)
                .lineLimit(1)
            
            Text((product.price?.decimalValue ?? 0).asCurrency())
                .foregroundStyle(.secondary)
            
            Button(action: onAdd) {
                Label("Add", systemImage: "cart.badge.plus")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(.secondary.opacity(0.15), lineWidth: 1)
        )
    }
}


#Preview {
    ShopView()
}
