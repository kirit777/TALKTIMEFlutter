import AudioToolbox
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "com.talktime.talktime/background_clock",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "playChime":
          AudioServicesPlaySystemSound(1057)
          result(true)
        case "startBackgroundClock":
          guard let args = call.arguments as? [String: Any],
                let intervalMinutes = args["intervalMinutes"] as? Int else {
            result(false)
            return
          }
          let windowEnabled = args["windowEnabled"] as? Bool ?? true
          let startMin = args["windowStartMinutes"] as? Int ?? (8 * 60)
          let endMin = args["windowEndMinutes"] as? Int ?? (21 * 60)
          self.scheduleIosTimeNotifications(
            intervalMinutes: max(1, intervalMinutes),
            windowEnabled: windowEnabled,
            startMin: startMin,
            endMin: endMin
          )
          result(true)
        case "stopBackgroundClock":
          UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
          result(true)
        case "requestBatteryOptimizationExemption":
          result(true)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func isWithinWindow(nowMin: Int, startMin: Int, endMin: Int) -> Bool {
    if startMin == endMin { return true }
    if startMin < endMin {
      return nowMin >= startMin && nowMin <= endMin
    }
    return nowMin >= startMin || nowMin <= endMin
  }

  private func scheduleIosTimeNotifications(
    intervalMinutes: Int,
    windowEnabled: Bool,
    startMin: Int,
    endMin: Int
  ) {
    let center = UNUserNotificationCenter.current()
    center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
      guard granted else { return }
      center.removeAllPendingNotificationRequests()

      let calendar = Calendar.current
      let now = Date()
      let hour = calendar.component(.hour, from: now)
      let minute = calendar.component(.minute, from: now)
      let minutesSinceMidnight = hour * 60 + minute
      let startOfDay = calendar.startOfDay(for: now)

      var scheduledCount = 0
      var step = 1
      while scheduledCount < 32 && step < 500 {
        let slotMinutes = ((minutesSinceMidnight / intervalMinutes) + step) * intervalMinutes
        step += 1
        guard let fireDate = calendar.date(byAdding: .minute, value: slotMinutes, to: startOfDay) else {
          continue
        }
        let fireHour = calendar.component(.hour, from: fireDate)
        let fireMinute = calendar.component(.minute, from: fireDate)
        let fireMinOfDay = fireHour * 60 + fireMinute

        if windowEnabled && !self.isWithinWindow(nowMin: fireMinOfDay, startMin: startMin, endMin: endMin) {
          continue
        }

        let formatter = DateFormatter()
        formatter.timeStyle = .short

        let content = UNMutableNotificationContent()
        content.title = "TalkTime"
        content.body = "It is \(formatter.string(from: fireDate))."
        content.sound = .default

        let comps = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(
          identifier: "talktime_ios_slot_\(scheduledCount)",
          content: content,
          trigger: trigger
        )
        center.add(request)
        scheduledCount += 1
      }
    }
  }
}