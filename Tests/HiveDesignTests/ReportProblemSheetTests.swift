#if canImport(UIKit)
import Foundation
import HiveKit
import SwiftUI
import Testing
@testable import HiveDesign

struct ReportProblemSheetTests {
    private struct StubSink: HiveProblemSink {
        func submit(_ report: HiveProblemReport) async throws -> HiveProblemTask {
            report.asTask()
        }
    }

    @Test @MainActor func sheetBuildsWithMetadataAndSink() {
        let view = HiveReportProblemSheet(
            app: "HiveTempo",
            version: "1.0 (42)",
            appState: ["tab": "Today"],
            sink: StubSink()
        )
        _ = view.body
        #expect(HiveApp.shown(view.app) == "HiveMind AI")
        #expect(view.version == "1.0 (42)")
    }
}
#endif
