//
//  RootView.swift
//  Sales
//
//  Root: Auth check, then main app with burger menu or login.
//

import SwiftUI
import SwiftData

struct RootView: View {
    @State private var isLoggedIn: Bool = KeychainService.shared.isLoggedIn()
    @State private var selectedMenuItem: MenuItem? = .dashboard
    @State private var isMenuOpen = false

    var body: some View {
        Group {
            if isLoggedIn {
                mainContent
            } else {
                LoginView { isLoggedIn = true }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var mainContent: some View {
        NavigationStack {
            VStack(spacing: 0) {
                contentForSelectedMenu
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                BottomTabBar(selectedItem: $selectedMenuItem)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { isMenuOpen.toggle() }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.title2)
                            .foregroundStyle(.primary)
                    }
                }
            }
        }
        .overlay(alignment: .leading) {
            if isMenuOpen {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture { withAnimation { isMenuOpen = false } }
            }
        }
        .overlay(alignment: .leading) {
            if isMenuOpen {
                SideMenuView(selectedItem: $selectedMenuItem, isMenuOpen: $isMenuOpen) {
                    KeychainService.shared.logout()
                    isLoggedIn = false
                }
                .transition(.move(edge: .leading))
                .zIndex(1)
            }
        }
        .onAppear {
            if selectedMenuItem == nil { selectedMenuItem = .dashboard }
        }
    }

    @ViewBuilder
    private var contentForSelectedMenu: some View {
        switch selectedMenuItem {
        case .dashboard:
            DashboardView()
        case .sales:
            SalesListView()
        case .customers:
            CustomersListView()
        case .expenses:
            ExpensesListView()
        case .products:
            ProductsListView()
        case .settings:
            SettingsView()
        case .developer:
            DeveloperView()
        case .contact:
            ContactView()
        case .faq:
            FAQView()
        case .logout, .none:
            DashboardView()
        }
    }
}

// MARK: - Bottom Tab Bar

private struct BottomTabBar: View {
    @Binding var selectedItem: MenuItem?

    private let tabItems: [MenuItem] = [.dashboard, .sales, .products, .expenses, .customers]

    var body: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.white.opacity(0.1))

            HStack {
                ForEach(tabItems) { item in
                    tabButton(for: item)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .background(AppTheme.cardBackgroundLight.ignoresSafeArea(edges: .bottom))
        }
    }

    private func tabButton(for item: MenuItem) -> some View {
        let isSelected = selectedItem == item

        return Button {
            selectedItem = item
        } label: {
            VStack(spacing: 4) {
                Image(systemName: item.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isSelected ? AppTheme.accent : AppTheme.secondaryText)

                Text(item.rawValue)
                    .font(.caption2)
                    .foregroundStyle(isSelected ? .primary : AppTheme.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
