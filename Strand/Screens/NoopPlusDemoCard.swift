#if NOOPPLUS
import SwiftUI
import StrandDesign

/// Settings card for the NOOP+ demo mode (see `NoopPlusDemo`). The switch writes the preference; the
/// running app keeps the mode it launched with, so a change offers to close the app and applies on the
/// next launch.
struct NoopPlusDemoCard: View {
    @AppStorage(NoopPlusDemo.defaultsKey) private var demoMode = true

    private var pendingRestart: Bool { demoMode != NoopPlusDemo.isActive }

    var body: some View {
        StrandCard(padding: NoopMetrics.space5) {
            VStack(alignment: .leading, spacing: NoopMetrics.space4) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("NOOP+").strandOverline()
                    HStack(spacing: NoopMetrics.space2 + 2) {
                        Image(systemName: "play.rectangle.on.rectangle")
                            .foregroundStyle(StrandPalette.accent)
                            .accessibilityHidden(true)
                        Text("Demo mode")
                            .font(StrandFont.title2)
                            .foregroundStyle(StrandPalette.textPrimary)
                    }
                }
                Text(NoopPlusDemo.isActive
                     ? "Showing 120 days of synthetic data. No strap is paired and nothing is read from or written to Apple Health. Your real data is kept separately and returns when demo mode is off."
                     : "Explore every screen with 120 days of synthetic data, without pairing a strap. Your real data stays untouched in its own store.")
                    .font(StrandFont.subhead)
                    .foregroundStyle(StrandPalette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                Toggle(isOn: $demoMode) {
                    Text("Demo mode")
                        .font(StrandFont.subhead)
                        .foregroundStyle(StrandPalette.textPrimary)
                }
                .toggleStyle(.switch)
                .tint(StrandPalette.accent)

                if pendingRestart {
                    Text("Takes effect after NOOP+ restarts.")
                        .font(StrandFont.caption)
                        .foregroundStyle(StrandPalette.textTertiary)
                    Button {
                        // Private sideloaded build: closing the process is the simplest way to reopen
                        // on the other store. The preference is already saved by @AppStorage.
                        UserDefaults.standard.synchronize()
                        exit(0)
                    } label: {
                        Text("Close NOOP+ now")
                            .font(StrandFont.subhead)
                            .foregroundStyle(StrandPalette.accent)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
#endif
