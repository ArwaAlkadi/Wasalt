//
//  MetroLinesSheet.swift
//  Wasalt
//

import SwiftUI
import CoreLocation

struct MetroLinesSheet: View {

    @Environment(\.colorScheme) var colorScheme
    
    @Binding var showSheet: Bool
    @Binding var showTrackingSheet: Bool
    @Binding var currentDetent: PresentationDetent
    
    @State private var selectedLine: MetroLine? = nil
    @State private var nearestStation: Station? = nil
    @State private var searchText: String = ""
    @State private var navigatedFromSearch: Bool = false
    
    @ObservedObject var metroVM: MetroTripViewModel
    @ObservedObject var permissionsVM: PermissionsViewModel

    let getCurrentLocation: () -> CLLocation?

    // MARK: - Fuzzy Match
    private func fuzzyScore(_ query: String, _ target: String) -> Int {
        let q = query.lowercased()
        let t = target.lowercased()
        if t == q { return 100 }
        if t.hasPrefix(q) { return 90 }
        if t.contains(q) { return 70 }
        var qi = q.startIndex
        var score = 0
        var consecutiveBonus = 0
        for char in t {
            if qi < q.endIndex && char == q[qi] {
                consecutiveBonus += 1
                score += 10 + consecutiveBonus
                qi = q.index(after: qi)
            } else {
                consecutiveBonus = 0
            }
        }
        return qi == q.endIndex ? score : 0
    }

    // MARK: - Search Results
    private var searchResults: [(station: Station, line: MetroLine)] {
        guard !searchText.isEmpty else { return [] }
        let query = searchText.trimmingCharacters(in: .whitespaces)

        let lineMatches = MetroLine.allCases.filter { line in
            fuzzyScore(query, line.displayName) > 0
        }
        if !lineMatches.isEmpty {
            return lineMatches.flatMap { line in
                line.stations.map { ($0, line) }
            }
        }

        var results: [(station: Station, line: MetroLine, score: Int)] = []
        for line in MetroLine.allCases {
            for station in line.stations {
                let score = fuzzyScore(query, station.name)
                if score > 0 {
                    results.append((station, line, score))
                }
            }
        }
        return results
            .sorted { $0.score > $1.score }
            .map { ($0.station, $0.line) }
    }

    var body: some View {
        NavigationStack {
            ZStack {

                Color.stationGreen2
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    
                    HStack {
                        Text("metroLines.header".localized)
                            .font(.title2.bold())
                            .padding(.top, 20)
                            .padding(.horizontal, 10)
                            .foregroundColor(.white)
                        
                        Spacer()
                    }
                    
                    // MARK: - Nearest Station Text
                    if let nearest = nearestStation, searchText.isEmpty {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "location.fill")
                                .foregroundColor(.white)
                                .font(.body)
                            
                            HStack(alignment: .top, spacing: 6) {
                                Text(String(format: "metroLines.nearestStation".localized, nearest.name))
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                
                                let lines = displayLines(for: nearest)
                                
                                if !lines.isEmpty {
                                    HStack(spacing: 2) {
                                        if lines.count > 1 {
                                            Image(systemName: "arrow.trianglehead.2.clockwise")
                                                .font(.footnote)
                                                .foregroundStyle(.white)
                                        }
                                        ForEach(lines, id: \.self) { line in
                                            Image(systemName: "circlebadge.fill")
                                                .foregroundStyle(line.color)
                                                .font(.body.bold())
                                        }
                                    }
                                    .padding(.horizontal, 3)
                                    .padding(.vertical, 4)
                                    .background(
                                        Group {
                                            if lines.count > 1 {
                                                RoundedRectangle(cornerRadius: 20)
                                                    .fill(
                                                        colorScheme == .dark
                                                        ? Color.gray.opacity(0.5)
                                                        : Color.white.opacity(0.3)
                                                    )
                                            }
                                        }
                                    )
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                    }
                    
                    // MARK: - Content
                    if searchText.isEmpty {
                        ScrollView {
                            ForEach(MetroLine.allCases) { line in
                                Button {
                                    selectedLine = line
                                    metroVM.filterStations(for: line)
                                    metroVM.statusText = ""
                                } label: {
                                    HStack {
                                        Circle()
                                            .fill(line.color)
                                            .frame(width: 20, height: 20)
                                        Text(line.displayName)
                                            .foregroundColor(.black)
                                        Spacer()
                                    }
                                    .frame(height: 40)
                                    .padding()
                                    .background(Color.stationGreen1)
                                    .cornerRadius(12)
                                }
                            }
                        }
                    } else if searchResults.isEmpty {
                        VStack (spacing: 10){
                            Spacer()
                            Image(systemName: "exclamationmark.magnifyingglass")
                                .foregroundColor(.white.opacity(0.7))
                                .font(.title)
                            
                            Text("sheet.noResults".localized)
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            ForEach(Array(searchResults.enumerated()), id: \.offset) { _, result in
                                Button {
                                    navigatedFromSearch = true
                                    selectedLine = result.line
                                    metroVM.filterStations(for: result.line)
                                    metroVM.selectDestination(result.station)
                                    metroVM.statusText = ""
                                } label: {
                                    HStack {
                                        Circle()
                                            .fill(result.line.color)
                                            .frame(width: 20, height: 20)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(result.station.name)
                                                .foregroundColor(.black)
                                                .font(.body)
                                            Text(result.line.displayName)
                                                .foregroundColor(.black.opacity(0.5))
                                                .font(.caption)
                                        }
                                        Spacer()
                                        Image(systemName: Locale.current.language.languageCode?.identifier == "ar" ? "chevron.left" : "chevron.right")
                                            .font(.body.bold())
                                            .foregroundColor(.black.opacity(0.5))
                                    }
                                    .frame(minHeight: 40)
                                    .padding()
                                    .background(Color.stationGreen1)
                                    .cornerRadius(12)
                                }
                            }
                        }
                    }
                    
                    // MARK: - Search Bar
                    if currentDetent == .large {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.white.opacity(0.8))
                                .font(.body.bold())
                            
                            TextField("", text: $searchText, prompt:
                                        Text("sheet.search".localized)
                                .foregroundColor(.white.opacity(0.5))
                            )
                            .foregroundColor(.white)
                            .tint(.white)
                            .submitLabel(.search)
                            
                            if !searchText.isEmpty {
                                Button {
                                    searchText = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.white.opacity(0.7))
                                        .font(.body)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 40)
                                .fill(Color.white.opacity(0.15))
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding()
                .background(Color.stationGreen2)
                .cornerRadius(20)
                .onAppear {
                    updateNearestStation()
                }
                .navigationDestination(
                    isPresented: Binding(
                        get: { selectedLine != nil },
                        set: { if !$0 { selectedLine = nil } }
                    )
                ) {
                    if let line = selectedLine {
                        StationSheetView(
                            metroVM: metroVM,
                            permissionsVM: permissionsVM,
                            showSheet: $showSheet,
                            getCurrentLocation: getCurrentLocation,
                            line: line
                        )
                        .background(Color.stationGreen2)
                        .onDisappear {
                            if !navigatedFromSearch {
                                searchText = ""
                            }
                            navigatedFromSearch = false
                            selectedLine = nil
                        }
                    }
                }
                
            }
        }
    }

    // MARK: - Helpers
    private func updateNearestStation() {
        guard let location = getCurrentLocation() else { return }
        nearestStation = MetroData.allStations.min { lhs, rhs in
            let lhsLoc = CLLocation(latitude: lhs.coordinate.latitude, longitude: lhs.coordinate.longitude)
            let rhsLoc = CLLocation(latitude: rhs.coordinate.latitude, longitude: rhs.coordinate.longitude)
            return lhsLoc.distance(from: location) < rhsLoc.distance(from: location)
        }
    }

    private func displayLines(for station: Station) -> [MetroLine] {
        if station.isTransferStation, let lines = station.transferLines, !lines.isEmpty {
            return lines
        }
        return linesForStationByCoordinate(station)
    }

    private func linesForStationByCoordinate(_ station: Station) -> [MetroLine] {
        MetroLine.allCases.filter { line in
            line.stations.contains(where: { isSamePhysicalStation($0, station) })
        }
    }

    private func isSamePhysicalStation(_ a: Station, _ b: Station) -> Bool {
        let aLoc = CLLocation(latitude: a.coordinate.latitude, longitude: a.coordinate.longitude)
        let bLoc = CLLocation(latitude: b.coordinate.latitude, longitude: b.coordinate.longitude)
        return aLoc.distance(from: bLoc) < 25
    }
}

#Preview {
    StatefulPreviewWrapper(false) { value in
        MetroLinesSheet(
            showSheet: value,
            showTrackingSheet: .constant(false),
            currentDetent: .constant(.large),
            metroVM: MetroTripViewModel(stations: MetroData.yellowLineStations),
            permissionsVM: PermissionsViewModel(),
            getCurrentLocation: { nil }
        )
    }
}
