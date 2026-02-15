//
//  SettingsView.swift
//  Sales
//
//  Settings: iCloud sync, Language, Currency, Import/Export CSV.
//

import SwiftUI
import SwiftData
import Combine
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var products: [Product]
    @Query private var customers: [Customer]
    @Query(sort: \Sale.date, order: .reverse) private var sales: [Sale]
    @Query private var expenses: [Expense]
    @ObservedObject private var settings = AppSettings.shared
    @State private var showExportSheet = false
    @State private var showImportPicker = false
    @State private var exportCSV: String = ""
    @State private var importError: String?
    @State private var importSuccess = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                List {
                    Section {
                        Toggle("Sync to iCloud", isOn: $settings.iCloudSyncEnabled)
                            .tint(AppTheme.profitGreen)
                        Text("Restart the app for iCloud sync to take effect.")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    } header: {
                        Text("Sync")
                    }
                    .listRowBackground(AppTheme.cardBackground)

                    Section("Language") {
                        Picker("Language", selection: $settings.language) {
                            ForEach(AppLanguage.allCases) { lang in
                                Text(lang.displayName).tag(lang)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    .listRowBackground(AppTheme.cardBackground)

                    Section("Currency") {
                        Picker("Currency", selection: $settings.currency) {
                            ForEach(AppCurrency.allCases) { curr in
                                Text("\(curr.rawValue) (\(curr.symbol))").tag(curr)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    .listRowBackground(AppTheme.cardBackground)

                    Section("Data") {
                        Button {
                            exportCSV = DataExportImport.exportToCSV(
                                products: products,
                                customers: customers,
                                sales: sales,
                                expenses: expenses
                            )
                            showExportSheet = true
                        } label: {
                            Label("Export to CSV", systemImage: "square.and.arrow.up")
                        }
                        .foregroundStyle(.primary)

                        Button {
                            showImportPicker = true
                        } label: {
                            Label("Import from CSV", systemImage: "square.and.arrow.down")
                        }
                        .foregroundStyle(.primary)
                    }
                    .listRowBackground(AppTheme.cardBackground)

                    if let err = importError {
                        Section {
                            Text(err)
                                .foregroundStyle(AppTheme.lossRed)
                                .font(.caption)
                        }
                        .listRowBackground(AppTheme.cardBackground)
                    }
                    if importSuccess {
                        Section {
                            Text("Import completed successfully.")
                                .foregroundStyle(AppTheme.profitGreen)
                                .font(.caption)
                        }
                        .listRowBackground(AppTheme.cardBackground)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showExportSheet) {
                if #available(iOS 16.0, *) {
                    ShareSheet(items: [csvExportURL() ?? exportCSV])
                } else {
                    Text(exportCSV)
                        .padding()
                }
            }
            .fileImporter(
                isPresented: $showImportPicker,
                allowedContentTypes: [.plainText, .commaSeparatedText],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    guard url.startAccessingSecurityScopedResource() else {
                        importError = "Could not access file"
                        return
                    }
                    defer { url.stopAccessingSecurityScopedResource() }
                    do {
                        let data = try Data(contentsOf: url)
                        guard let str = String(data: data, encoding: .utf8) else {
                            importError = "Invalid file encoding"
                            return
                        }
                        try DataExportImport.importFromCSV(str, modelContext: modelContext)
                        importError = nil
                        importSuccess = true
                    } catch {
                        importError = error.localizedDescription
                        importSuccess = false
                    }
                case .failure(let err):
                    importError = err.localizedDescription
                }
            }
        }
    }

    private func csvExportURL() -> URL? {
        let temp = FileManager.default.temporaryDirectory
        let name = "SimpleSalesRecorder_\(Date().timeIntervalSince1970).csv"
        let url = temp.appendingPathComponent(name)
        do {
            try exportCSV.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}

@available(iOS 16.0, *)
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
