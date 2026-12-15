// Picks which time to draw: the real time at night, or 9 pm tonight during the day.
import Foundation

public enum NightSkyTime {
    public static func timeToDraw(for date: Date, calendar: Calendar = .current) -> Date {
        let hour = calendar.component(.hour, from: date)
        let isDaytime = hour >= 6 && hour < 18
        if isDaytime {
            let ninePM = calendar.date(bySettingHour: 21, minute: 0, second: 0, of: date)
            return ninePM ?? date
        }
        return date
    }
}
