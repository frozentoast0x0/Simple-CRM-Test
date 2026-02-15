//
//  DashboardView.swift
//  Sales
//
//  Simple Sales Recorder - Dashboard.
//

import SwiftUI
import SwiftData
import Charts
import Combine

enum SalesChartRange: String, CaseIterable, Identifiable {
    case today = "Today"
    case last7 = "Last 7 days"
    case last30 = "Last 30 days"
    case last90 = "Last 90 days"
    case thisYear = "This year"
    case allTime = "All time"
    case custom = "Custom range"
    var id: String { rawValue }

    var startDate: Date? {
        let cal = Calendar.current
        let now = Date()
        switch self {
        case .today: return cal.startOfDay(for: now)
        case .last7: return cal.date(byAdding: .day, value: -7, to: now)
        case .last30: return cal.date(byAdding: .day, value: -30, to: now)
        case .last90: return cal.date(byAdding: .day, value: -90, to: now)
        case .thisYear: return cal.date(from: cal.dateComponents([.year], from: now))
        case .allTime, .custom: return nil
        }
    }

    /// Daily for short ranges, weekly for 90d, monthly for year/all. Custom uses day.
    var bucket: Calendar.Component {
        switch self {
        case .today, .last7, .last30: return .day
        case .last90: return .weekOfYear
        case .thisYear, .allTime, .custom: return .month
        }
    }
}

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Sale.date, order: .reverse) private var sales: [Sale]
    @Query private var customers: [Customer]
    @Query private var products: [Product]
    @Query private var expenses: [Expense]
    @ObservedObject private var settings = AppSettings.shared
    @State private var chartRange: SalesChartRange = .last30
    @State private var selectedChartDate: Date? = nil
    @State private var customStartDate = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
    @State private var customEndDate = Date()
    @State private var showCustomRangeSheet = false

    private var totalSales: Double {
        sales.reduce(0) { $0 + $1.totalSaleSum }
    }

    private var totalCost: Double {
        sales.reduce(0) { $0 + $1.totalCostSum }
    }

    private var netProfit: Double {
        totalSales - totalCost
    }

    private var totalExpense: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    private var filteredSales: [Sale] {
        let cal = Calendar.current
        switch chartRange {
        case .custom:
            let start = cal.startOfDay(for: customStartDate)
            let end = cal.startOfDay(for: customEndDate).addingTimeInterval(86400)
            return sales.filter { $0.date >= start && $0.date < end }
        default:
            guard let start = chartRange.startDate else { return sales }
            return sales.filter { $0.date >= start }
        }
    }

    /// Aggregated by time bucket (day/week/month). Returns (date, total_sales) and period total.
    private var salesTimeSeries: (points: [(date: Date, totalSales: Double)], periodTotal: Double) {
        let cal = Calendar.current
        let bucket = chartRange.bucket
        var bucketStart: (Date) -> Date
        switch bucket {
        case .day:
            bucketStart = { d in cal.date(from: cal.dateComponents([.year, .month, .day], from: d))! }
        case .weekOfYear:
            bucketStart = { d in cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: d))! }
        case .month:
            bucketStart = { d in cal.date(from: cal.dateComponents([.year, .month], from: d))! }
        default:
            bucketStart = { d in cal.date(from: cal.dateComponents([.year, .month, .day], from: d))! }
        }
        var sums: [Date: Double] = [:]
        for sale in filteredSales {
            let key = bucketStart(sale.date)
            sums[key, default: 0] += sale.totalSaleSum
        }
        let periodTotal = sums.values.reduce(0, +)
        let points = sums.sorted(by: { $0.key < $1.key }).map { (date: $0.key, totalSales: $0.value) }
        return (points, periodTotal)
    }

    private var chartPoints: [(date: Date, totalSales: Double)] { salesTimeSeries.points }
    private var periodTotalSales: Double { salesTimeSeries.periodTotal }

    /// Nearest point to selected date for tooltip.
    private var selectedPoint: (date: Date, totalSales: Double)? {
        guard let t = selectedChartDate else { return nil }
        return chartPoints.min(by: { abs($0.date.timeIntervalSince(t)) < abs($1.date.timeIntervalSince(t)) })
    }

    private var totalSalesChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("Total Sales")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                Spacer()
                Text(settings.formattedMoney(periodTotalSales))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }

            HStack {
                Picker("Range", selection: $chartRange) {
                    ForEach(SalesChartRange.allCases) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
                .pickerStyle(.menu)
                .tint(AppTheme.chartLine)
                if chartRange == .custom {
                    Button("Set range") { showCustomRangeSheet = true }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.chartLine)
                }
            }
            .onChange(of: chartRange) { _, new in
                if new == .custom { showCustomRangeSheet = true }
            }

            if !chartPoints.isEmpty {
                ZStack(alignment: .top) {
                    Chart(chartPoints, id: \.date) { item in
                        LineMark(
                            x: .value("Date", item.date),
                            y: .value("Sales", item.totalSales)
                        )
                        .foregroundStyle(AppTheme.chartLine)
                        .interpolationMethod(.catmullRom)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                        PointMark(
                            x: .value("Date", item.date),
                            y: .value("Sales", item.totalSales)
                        )
                        .foregroundStyle(AppTheme.chartLine)
                        .symbolSize(selectedPoint?.date == item.date ? 14 : 8)
                    }
                    .chartXSelection(value: $selectedChartDate)
                    .chartYAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
                                .foregroundStyle(Color.white.opacity(0.12))
                            AxisValueLabel()
                                .foregroundStyle(AppTheme.secondaryText.opacity(0.9))
                        }
                    }
                    .chartXAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                                .foregroundStyle(AppTheme.secondaryText.opacity(0.9))
                        }
                    }
                    .frame(height: 220)

                    if let point = selectedPoint {
                        HStack(spacing: 0) {
                            Spacer()
                            VStack(alignment: .leading, spacing: 6) {
                                Text(point.date, style: .date)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(AppTheme.secondaryText)
                                Text(settings.formattedMoney(point.totalSales))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(Color(white: 0.22))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                            .padding(.top, 8)
                            Spacer()
                        }
                    }
                }
            } else {
                Text("No sales in this range")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText.opacity(0.9))
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
            }
        }
        .padding(20)
        .background(Color(white: 0.12))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }

    private var top5Products: [(product: Product, sold: Int)] {
        products
            .map { (product: $0, sold: $0.totalUnitsSold) }
            .filter { $0.sold > 0 }
            .sorted { $0.sold > $1.sold }
            .prefix(5)
            .map { ($0.product, $0.sold) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Simple Sales Recorder")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)

                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        statCard(title: "Total Sales", value: settings.formattedMoney(totalSales), icon: "dollarsign.circle.fill")
                        statCard(title: "Net Profit", value: settings.formattedMoney(netProfit), icon: "chart.line.uptrend.xyaxis", isProfit: true)
                    }
                    HStack(spacing: 12) {
                        statCard(title: "Total Expense", value: settings.formattedMoney(totalExpense), icon: "arrow.down.circle.fill")
                        statCard(title: "Customers", value: "\(customers.count)", icon: "person.2.fill")
                    }
                }

                totalSalesChartCard
                    .sheet(isPresented: $showCustomRangeSheet) {
                        customRangeSheet
                    }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Top 5 Selling Products")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    ForEach(Array(top5Products.enumerated()), id: \.offset) { index, item in
                        HStack {
                            Text("\(index + 1).")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(width: 20, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.product.name)
                                    .font(.subheadline.weight(.medium))
                                Text("Units sold: \(item.sold) · Stock: \(item.product.inventoryStock)")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(Color(white: 0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    if top5Products.isEmpty {
                        Text("No sales yet")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .appCard()
            }
            .padding()
        }
        .background(AppTheme.background)
    }

    private var customRangeSheet: some View {
        NavigationStack {
            Form {
                Section("From") {
                    DatePicker("Start", selection: $customStartDate, displayedComponents: .date)
                }
                Section("To") {
                    DatePicker("End", selection: $customEndDate, displayedComponents: .date)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle("Custom range")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showCustomRangeSheet = false }
                        .foregroundStyle(AppTheme.chartLine)
                }
            }
        }
    }

    private func shortDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MM/dd"
        return f.string(from: d)
    }

    private func statCard(title: String, value: String, icon: String, isProfit: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(isProfit ? AppTheme.profitGreen : AppTheme.accent)
            Text(title)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            Text(value)
                .font(.headline)
                .foregroundStyle(isProfit ? AppTheme.profitGreen : .primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }
}
