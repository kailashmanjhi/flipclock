import Foundation
import Combine
import SwiftUI

class ClockViewModel: ObservableObject {
    @Published var hourDigit1: String = "0"
    @Published var hourDigit2: String = "0"
    @Published var minuteDigit1: String = "0"
    @Published var minuteDigit2: String = "0"
    @Published var secondDigit1: String = "0"
    @Published var secondDigit2: String = "0"
    @Published var dateString: String = ""
    
    private var timer: AnyCancellable?
    private let settings: AppSettings
    private var cancellables = Set<AnyCancellable>()
    
    init(settings: AppSettings = .shared) {
        self.settings = settings
        updateTime()
        startTimer()
        
        // If settings change, update the clock immediately
        settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                // Delay slightly to let the @AppStorage update its value
                DispatchQueue.main.async {
                    self?.updateTime()
                }
            }
            .store(in: &cancellables)
    }
    
    func startTimer() {
        timer = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateTime()
            }
    }
    
    func updateTime() {
        let date = Date()
        let calendar = Calendar.current
        
        var hour = calendar.component(.hour, from: date)
        if !settings.use24HourTime {
            hour = hour % 12
            if hour == 0 { hour = 12 }
        }
        
        let minute = calendar.component(.minute, from: date)
        let second = calendar.component(.second, from: date)
        
        let hourString = String(format: "%02d", hour)
        let minuteString = String(format: "%02d", minute)
        let secondString = String(format: "%02d", second)
        
        let h1 = String(hourString.prefix(1))
        let h2 = String(hourString.suffix(1))
        
        let m1 = String(minuteString.prefix(1))
        let m2 = String(minuteString.suffix(1))
        
        let s1 = String(secondString.prefix(1))
        let s2 = String(secondString.suffix(1))
        
        if hourDigit1 != h1 { hourDigit1 = h1 }
        if hourDigit2 != h2 { hourDigit2 = h2 }
        if minuteDigit1 != m1 { minuteDigit1 = m1 }
        if minuteDigit2 != m2 { minuteDigit2 = m2 }
        if secondDigit1 != s1 { secondDigit1 = s1 }
        if secondDigit2 != s2 { secondDigit2 = s2 }
        
        // Update date string using current locale
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEEE, d MMMM yyyy" // e.g. "Saturday, 20 June 2026"
        let newDateString = formatter.string(from: date)
        if dateString != newDateString {
            dateString = newDateString
        }
    }
}
