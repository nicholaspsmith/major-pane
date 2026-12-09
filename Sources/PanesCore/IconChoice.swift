// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Nicholas Smith

/// Which icon Major Pane shows in the menu bar (Preferences… ▸ Menu Bar Icon), as stored under `key`.
///
/// Nothing stored, or anything this build doesn't know (an empty string, a
/// meter shape it doesn't draw, a typo), is Major Pane himself: an unreadable
/// choice never leaves the bar blank.
public enum IconChoice: Hashable {
    /// The display's windows drawn as tiles.
    case grid
    /// Major Pane, the mascot. The default (the Screen Grid was, before 1.16.0).
    case majorPane
    /// Monitor Lizard's Armonitor: the main display's brightness and Night Shift.
    case armonitor
    /// One of Monitor Lizard's brightness meters; the String is StatusItemKit's
    /// `MeterStyle` raw value ("arc", "gauge", …).
    case meter(String)

    /// The defaults key. The same one the app has always used for the
    /// grid/Major Pane choice, so a saved "grid" or "major-pane" is kept.
    public static let key = "IconStyle"

    private static let meterPrefix = "meter:"

    /// The meter shapes the app offers. Pie and Wedge were dropped in 1.11.0.
    public static let meters = ["arc", "gauge"]
    /// Dropped meters and the one a saved choice of them now reads as.
    public static let retiredMeters = ["pie": "arc", "wedge": "arc"]

    /// - Parameter knownMeters: the meter shapes this build can draw; a
    ///   retired one reads as its replacement, any other `meter:` value as
    ///   Major Pane.
    public init(stored: String?, knownMeters: Set<String>) {
        switch stored {
        case "grid": self = .grid
        case "major-pane": self = .majorPane
        case "armonitor": self = .armonitor
        case let s? where s.hasPrefix(Self.meterPrefix):
            let raw = String(s.dropFirst(Self.meterPrefix.count))
            let shape = Self.retiredMeters[raw] ?? raw
            self = knownMeters.contains(shape) ? .meter(shape) : .majorPane
        default: self = .majorPane
        }
    }

    /// "grid" | "major-pane" | "armonitor" | "meter:<raw>"
    public var stored: String {
        switch self {
        case .grid: return "grid"
        case .majorPane: return "major-pane"
        case .armonitor: return "armonitor"
        case .meter(let raw): return Self.meterPrefix + raw
        }
    }
}
