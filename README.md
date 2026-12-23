# Ecommerce CoreData

A small iOS shopping app: browse products, fill a cart, check out, and look back at past orders. Built with SwiftUI and Core Data. All data is stored on the device, and checkout is simulated, so no payment is taken.

## Features

- Browse products in a grid, filter by category, and search by name or description
- Add products to the cart, change quantities, and see the total
- Check out to turn the cart into an order
- View past orders with their items, quantities, and prices
- Manage categories and products from the Admin tab
- Sample products and categories are added on first launch

## Requirements

- iOS 26.1 or later (iPhone or iPad)
- A version of Xcode that includes the iOS 26.1 SDK or later

There are no third-party dependencies.

## Getting started

1. Clone or download this repository.
2. Open `Ecommerce CoreData.xcodeproj` in Xcode.
3. Choose a simulator and press **Cmd+R**.

To run on a physical device, select your own team under **Signing & Capabilities** first.

## Project structure

```
Ecommerce CoreData/
├── Ecommerce_CoreDataApp.swift       App entry point
├── ContentView.swift                 Tab bar (Shop, Cart, Admin)
├── Persistence.swift                 Core Data stack
├── Ecommerce_CoreData.xcdatamodeld   Core Data model
├── Model/EcommerceHolder.swift       App state, fetching, cart, and checkout
├── Helpers/Helper.swift              Currency formatting
└── Views/
    ├── ShopView.swift                Product grid, search, and categories
    ├── CartView.swift                Cart and checkout
    ├── OrdersView.swift              Order history and details
    ├── AdminView.swift               Category and product management
    └── AddedToast.swift              "Added to cart" message
```

## Data model

| Entity | Purpose |
|---|---|
| `Category` | Groups products |
| `Product` | Name, details, price, and SF Symbol image |
| `CartItem` | A product and quantity in the cart |
| `Order` | Date and total of a completed checkout |
| `OrderItem` | Name, price, and quantity copied at checkout, so past orders stay the same if a product changes |
