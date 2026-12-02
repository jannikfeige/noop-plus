import Foundation

/// NOOP+ demo mode (fork-only, compiled in when the build sets the `NOOPPLUS` condition).
///
/// While active, the app runs on a separate, synthetic store with nothing paired:
/// - the database lives in `OpenWhoopDemo/` instead of `OpenWhoop/` (`StorePaths`), so real data is
///   never mixed with demo data and comes back untouched when demo mode is turned off;
/// - `AppleDemoSeeder` fills that store once with 120 deterministic synthetic days;
/// - every WHOOP connect / scan is a no-op (`BLEManager`), so no strap gets bonded to NOOP+;
/// - Apple Health is neither read into the demo store nor written from it (`HealthKitBridge`);
/// - onboarding / terms / What's New are skipped, so the full tab shell opens straight away.
///
/// The value is read ONCE per process: the store path, the seeder and the gates must agree for the
/// whole run, so a change made in Settings takes effect on the next launch.
enum NoopPlusDemo {
    static let defaultsKey = "noopplus.demoMode"

    /// True when this build is NOOP+ (the switch is shown and honoured only then).
    static var isAvailable: Bool {
        #if NOOPPLUS
        return true
        #else
        return false
        #endif
    }

    /// Demo mode for this process. Defaults to ON for NOOP+ until the user turns it off, because NOOP+
    /// is installed beside the official app, which keeps the strap.
    static let isActive: Bool = {
        guard isAvailable else { return false }
        return UserDefaults.standard.object(forKey: defaultsKey) as? Bool ?? true
    }()

    /// Store folder name under Application Support.
    static var storeFolderName: String { isActive ? "OpenWhoopDemo" : "OpenWhoop" }
}
