//
//  SideMenuView.swift
//  Sales
//
//  Burger menu: Dashboard, Sales, Customers, Expenses, Products, Settings, Developer, Contact, FAQ, Logout.
//

import SwiftUI
import SwiftData

enum MenuItem: String, CaseIterable, Identifiable {
    case dashboard = "Dashboard"
    case sales = "Sales"
    case customers = "Customers"
    case expenses = "Expenses"
    case products = "Products"
    case settings = "Settings"
    case developer = "Developer"
    case contact = "Contact"
    case faq = "FAQ"
    case logout = "Logout"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dashboard: return "chart.pie.fill"
        case .sales: return "cart.fill"
        case .customers: return "person.2.fill"
        case .expenses: return "arrow.down.circle.fill"
        case .products: return "cube.box.fill"
        case .settings: return "gearshape.fill"
        case .developer: return "hammer.fill"
        case .contact: return "envelope.fill"
        case .faq: return "questionmark.circle.fill"
        case .logout: return "rectangle.portrait.and.arrow.right"
        }
    }

    var isDestructive: Bool { self == .logout }
}

struct SideMenuView: View {
    @Binding var selectedItem: MenuItem?
    @Binding var isMenuOpen: Bool
    var onLogout: () -> Void

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.title)
                        .foregroundStyle(AppTheme.profitGreen)
                    Text("Simple Sales Recorder")
                        .font(.headline)
                        .foregroundStyle(.primary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 56)
                .padding(.bottom, 24)

                ForEach(MenuItem.allCases) { item in
                    if item == .logout {
                        Button {
                            selectedItem = item
                            isMenuOpen = false
                            onLogout()
                        } label: {
                            menuRow(item: item)
                        }
                        .foregroundStyle(item.isDestructive ? AppTheme.lossRed : .primary)
                    } else {
                        Button {
                            selectedItem = item
                            isMenuOpen = false
                        } label: {
                            menuRow(item: item)
                        }
                        .foregroundStyle(.primary)
                    }
                }
                Spacer()
            }
        }
        .frame(maxWidth: 280)
    }

    private func menuRow(item: MenuItem) -> some View {
        HStack(spacing: 14) {
            Image(systemName: item.icon)
                .font(.body)
                .frame(width: 24, alignment: .center)
            Text(item.rawValue)
                .font(.body)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
