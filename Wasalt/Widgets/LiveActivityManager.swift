//
//  LiveActivityManager.swift
//  Wasalt
//

import ActivityKit
import Foundation

final class LiveActivityManager {
    
    static let shared = LiveActivityManager()
    private var currentActivity: Activity<MetroActivityAttributes>?
    
    // MARK: - Start
    func startActivity(
        lineName: String,
        lineColor: String,
        startStation: String,
        destination: String,
        etaMinutes: Int,
        stationsRemaining: Int,
        nextStation: String,
        stations: [String],
        currentIndex: Int
    ) {

        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let attributes = MetroActivityAttributes(
            lineName: lineName,
            lineColor: lineColor
        )

        let state = MetroActivityAttributes.ContentState(
            startStation: startStation,
            destination: destination,
            etaMinutes: etaMinutes,
            stationsRemaining: stationsRemaining,
            nextStation: nextStation,
            stations: stations,
            currentStationIndex: currentIndex
        )

        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: .init(state: state, staleDate: nil)
            )
        } catch {
            print("❌ LiveActivity start error:", error)
        }
    }
    
    // MARK: - Update
    func updateActivity(
        etaMinutes: Int,
        stationsRemaining: Int,
        nextStation: String,
        currentIndex: Int
    ) {

        guard let activity = currentActivity else { return }

        Task {

            let state = MetroActivityAttributes.ContentState(
                startStation: activity.content.state.startStation,
                destination: activity.content.state.destination,
                etaMinutes: etaMinutes,
                stationsRemaining: stationsRemaining,
                nextStation: nextStation,
                stations: activity.content.state.stations,
                currentStationIndex: currentIndex
            )

            await activity.update(.init(state: state, staleDate: nil))
        }
    }
    
    // MARK: - End
    func endActivity() {
        Task {
            await currentActivity?.end(nil, dismissalPolicy: .immediate)
            currentActivity = nil
        }
    }
}
