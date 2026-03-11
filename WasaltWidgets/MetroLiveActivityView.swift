//
//  MetroLiveActivityView.swift
//  WasaltWidgets
//

import ActivityKit
import WidgetKit
import SwiftUI

struct MetroLiveActivityView: Widget {

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MetroActivityAttributes.self) { context in

            // MARK: - Lock Screen / Notification Banner
            VStack(alignment: .leading, spacing: 8) {

                // MARK: - Next Station + Stations Remaining
                if !context.state.nextStation.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.up.right.circle.fill")
                            .font(.subheadline.bold())
                            .foregroundColor(.white.opacity(0.6))
                        Text("liveActivity.nextStation".localized)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                            .lineLimit(1)
                        Text(context.state.nextStation)
                            .font(.caption.bold())
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Spacer()
                        Text(stationsRemainingText(context.state.stationsRemaining))
                            .font(.caption.bold())
                            .foregroundColor(.mainGreen1)
                            .lineLimit(1)
                    }
                    .padding(.bottom, 4)
                }

                // MARK: - Route
                HStack(alignment: .center, spacing: 12) {

                    // Icons + Line
                    VStack(spacing: 0) {
                        Circle()
                            .foregroundColor(.mainGreen1)
                            .frame(width: 38, height: 38)
                            .overlay(
                                Image(systemName: "location.fill")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.black)
                            )
                        Rectangle()
                            .foregroundColor(.mainGreen1)
                            .frame(width: 2, height: 28)
                        Circle()
                            .foregroundColor(.mainGreen1)
                            .frame(width: 38, height: 38)
                            .overlay(
                                Image(systemName: "mappin")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.black)
                            )
                    }

                    // Labels
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("liveActivity.start".localized)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                                .lineLimit(1)
                            Text(context.state.startStation)
                                .font(.subheadline.bold())
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                        .frame(height: 28)

                        Spacer()

                        VStack(alignment: .leading, spacing: 1) {
                            Text("liveActivity.destination".localized)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                                .lineLimit(1)
                            Text(context.state.destination)
                                .font(.subheadline.bold())
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                        .frame(height: 28)
                    }
                    .frame(height: 92)

                    Spacer()
                }
            }
            .padding()
            .background(Color.black)

        } dynamicIsland: { context in

            DynamicIsland {

                DynamicIslandExpandedRegion(.leading) { }
                DynamicIslandExpandedRegion(.trailing) { }

                // MARK: - Dynamic Island Bottom
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {

                        // Next Station + Stations Remaining
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.up.right.circle.fill")
                                .font(.subheadline.bold())
                                .foregroundColor(.white.opacity(0.6))
                            Text("liveActivity.nextStation".localized)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                                .lineLimit(1)
                            Text(context.state.nextStation)
                                .font(.caption.bold())
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Spacer()
                            Text(stationsRemainingText(context.state.stationsRemaining))
                                .font(.caption.bold())
                                .foregroundColor(.mainGreen1)
                                .lineLimit(1)
                        }

                        HStack(spacing: 8) {

                            HStack(spacing: 6) {
                                Circle()
                                    .foregroundColor(.mainGreen1)
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Image(systemName: "location.fill")
                                            .font(.caption.bold())
                                            .foregroundColor(.black)
                                    )
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("liveActivity.start".localized)
                                        .font(.caption2)
                                        .foregroundColor(.white.opacity(0.6))
                                        .lineLimit(1)
                                    Text(context.state.startStation)
                                        .font(.caption.bold())
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            Spacer()
                                .overlay(
                                    Image(systemName: Locale.current.language.languageCode?.identifier == "ar" ? "arrow.left" : "arrow.right")
                                        .foregroundColor(.mainGreen1)
                                        .font(.caption.bold())
                                )

                            HStack(spacing: 6) {
                                Circle()
                                    .foregroundColor(.mainGreen1)
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Image(systemName: "mappin")
                                            .font(.caption.bold())
                                            .foregroundColor(.black)
                                    )
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("liveActivity.destination".localized)
                                        .font(.caption2)
                                        .foregroundColor(.white.opacity(0.6))
                                        .lineLimit(1)
                                    Text(context.state.destination)
                                        .font(.caption.bold())
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                }

            } compactLeading: {
                Image(systemName: "tram.fill")
                    .foregroundColor(.mainGreen1)

            } compactTrailing: {
                Text(compactEtaText(for: context))
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .lineLimit(1)

            } minimal: {
                Image(systemName: "tram.fill")
                    .foregroundColor(.mainGreen1)
            }
        }
    }

    // MARK: - ETA Helpers
    private func etaText(for context: ActivityViewContext<MetroActivityAttributes>) -> String {
        if context.state.stationsRemaining == 1 {
            return "liveActivity.arrivingNext".localized
        }
        if context.state.etaMinutes == 0 {
            return "liveActivity.nearArrival".localized
        }
        return String(format: "liveActivity.etaValue".localized, "\(context.state.etaMinutes)")
    }

    private func compactEtaText(for context: ActivityViewContext<MetroActivityAttributes>) -> String {
        if context.state.stationsRemaining == 1 {
            return "liveActivity.compactNext".localized
        }
        if context.state.etaMinutes == 0 {
            return "liveActivity.compactNear".localized
        }
        return String(format: "liveActivity.compactEta".localized, "\(context.state.etaMinutes)")
    }
    
    private func stationsRemainingText(_ count: Int) -> String {
        switch count {
        case 1:
            return "liveActivity.stationsRemaining.one".localized
        case 2:
            return "liveActivity.stationsRemaining.two".localized
        case 3...10:
            return String(format: "liveActivity.stationsRemaining.many".localized, "\(count)")
        default:
            return String(format: "liveActivity.stationsRemaining.singular".localized, "\(count)")
        }
    }
}

extension String {
    var localized: String {
        NSLocalizedString(self, comment: "")
    }
}
