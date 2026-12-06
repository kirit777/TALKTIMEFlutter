import AppIntents
import AVFoundation
import SwiftUI
import WidgetKit

@available(iOS 17.0, *)
struct SpeakCurrentTimeIntent: AppIntent {
    static var title: LocalizedStringResource = "Speak Current Time"
    static var openAppWhenRun: Bool = false

    private static let synthesizer = AVSpeechSynthesizer()

    func perform() async throws -> some IntentResult {
        let defaults = UserDefaults(suiteName: "group.com.talktime.talktime")
        let ttsLocale = defaults?.string(forKey: "tts_locale") ?? "en-US"
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        let timeString = formatter.string(from: Date())

        let utterance = AVSpeechUtterance(string: timeString)
        utterance.voice = AVSpeechSynthesisVoice(language: ttsLocale)
        utterance.rate = 0.48
        Self.synthesizer.speak(utterance)
        return .result()
    }
}

struct TalkTimeWidgetEntry: TimelineEntry {
    let date: Date
    let watchFaceName: String
    let isAnalog: Bool
    let showDate: Bool
    let darkSurface: Bool
    let nextAnnouncementText: String
    let speakButtonLabel: String
}

struct TalkTimeTimelineProvider: TimelineProvider {
    private let suiteName = "group.com.talktime.talktime"

    func placeholder(in context: Context) -> TalkTimeWidgetEntry {
        TalkTimeWidgetEntry(
            date: Date(),
            watchFaceName: "Classic Dress",
            isAnalog: true,
            showDate: true,
            darkSurface: true,
            nextAnnouncementText: "Next announcement at 9:30 AM",
            speakButtonLabel: "Speak Time Now"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (TalkTimeWidgetEntry) -> Void) {
        completion(loadEntry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TalkTimeWidgetEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        var entries: [TalkTimeWidgetEntry] = []

        for offset in 0..<60 {
            if let entryDate = calendar.date(byAdding: .minute, value: offset, to: now) {
                entries.append(loadEntry(for: entryDate))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func loadEntry(for date: Date) -> TalkTimeWidgetEntry {
        let defaults = UserDefaults(suiteName: suiteName)
        return TalkTimeWidgetEntry(
            date: date,
            watchFaceName: defaults?.string(forKey: "active_watch_face_name") ?? "Classic Dress",
            isAnalog: defaults?.object(forKey: "is_analog_face") as? Bool ?? true,
            showDate: defaults?.object(forKey: "show_date") as? Bool ?? true,
            darkSurface: defaults?.object(forKey: "dark_surface") as? Bool ?? true,
            nextAnnouncementText: defaults?.string(forKey: "next_announcement_text") ?? "Active",
            speakButtonLabel: defaults?.string(forKey: "speak_button_label") ?? "Speak Time Now"
        )
    }
}

struct TalkTimeWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: TalkTimeWidgetEntry

    var body: some View {
        let bgColor = entry.darkSurface ? Color(red: 0.07, green: 0.09, blue: 0.15) : Color.white
        let fgColor = entry.darkSurface ? Color.white : Color(red: 0.06, green: 0.09, blue: 0.16)
        let subColor = entry.darkSurface ? Color.gray : Color.secondary

        Group {
            if family == .systemSmall {
                if #available(iOS 17.0, *) {
                    Button(intent: SpeakCurrentTimeIntent()) {
                        smallContent(fgColor: fgColor, subColor: subColor)
                    }
                    .buttonStyle(.plain)
                } else {
                    smallContent(fgColor: fgColor, subColor: subColor)
                        .widgetURL(URL(string: "talktime://speak-time"))
                }
            } else {
                VStack(alignment: family == .systemLarge ? .center : .leading, spacing: 8) {
                    Text(entry.watchFaceName)
                        .font(.caption.bold())
                        .foregroundColor(.blue)
                        .lineLimit(1)

                    if entry.isAnalog {
                        SwiftUIAnalogDialView(date: entry.date)
                            .frame(width: family == .systemLarge ? 140 : 88, height: family == .systemLarge ? 140 : 88)
                    } else {
                        Text(entry.date, style: .time)
                            .font(.system(size: family == .systemLarge ? 42 : 34, weight: .bold, design: .rounded))
                            .foregroundColor(fgColor)
                            .minimumScaleFactor(0.7)
                    }

                    if entry.showDate {
                        Text(entry.date, style: .date)
                            .font(.caption)
                            .foregroundColor(subColor)
                            .lineLimit(1)
                    }

                    if #available(iOS 17.0, *) {
                        Button(intent: SpeakCurrentTimeIntent()) {
                            Label(entry.speakButtonLabel, systemImage: "speaker.wave.2.fill")
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .widgetURL(URL(string: "talktime://open"))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(bgColor, for: .widget)
    }

    @ViewBuilder
    private func smallContent(fgColor: Color, subColor: Color) -> some View {
        VStack(spacing: 4) {
            if entry.isAnalog {
                SwiftUIAnalogDialView(date: entry.date)
                    .frame(width: 96, height: 96)
            } else {
                Text(entry.watchFaceName)
                    .font(.caption2.bold())
                    .foregroundColor(.blue)
                    .lineLimit(1)
                Text(entry.date, style: .time)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(fgColor)
                    .minimumScaleFactor(0.7)
                if entry.showDate {
                    Text(entry.date, style: .date)
                        .font(.caption2)
                        .foregroundColor(subColor)
                        .lineLimit(1)
                }
            }
        }
    }
}

struct SwiftUIAnalogDialView: View {
    let date: Date

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: size / 2, y: size / 2)
            let radius = size / 2 - 4
            let calendar = Calendar.current
            let hour = Double(calendar.component(.hour, from: date) % 12)
            let minute = Double(calendar.component(.minute, from: date))
            let hourAngle = Angle.degrees((hour + minute / 60.0) * 30.0 - 90.0)
            let minAngle = Angle.degrees(minute * 6.0 - 90.0)

            ZStack {
                Circle()
                    .stroke(Color.blue, lineWidth: 3)
                Path { path in
                    path.move(to: center)
                    path.addLine(to: CGPoint(
                        x: center.x + cos(hourAngle.radians) * radius * 0.52,
                        y: center.y + sin(hourAngle.radians) * radius * 0.52
                    ))
                }
                .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))

                Path { path in
                    path.move(to: center)
                    path.addLine(to: CGPoint(
                        x: center.x + cos(minAngle.radians) * radius * 0.76,
                        y: center.y + sin(minAngle.radians) * radius * 0.76
                    ))
                }
                .stroke(Color.blue, style: StrokeStyle(lineWidth: 3, lineCap: .round))

                Circle()
                    .fill(Color.blue)
                    .frame(width: 8, height: 8)
            }
        }
    }
}

struct TalkTimeWidget: Widget {
    let kind: String = "TalkTimeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TalkTimeTimelineProvider()) { entry in
            TalkTimeWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("TalkTime Talking Clock")
        .description("Displays the active analog or digital watch face and speaks time without opening the app.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}