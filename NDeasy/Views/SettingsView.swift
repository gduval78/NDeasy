import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(LanguageManager.self) private var languageManager

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    private var buildNumber: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Language") {
                    @Bindable var lm = languageManager
                    Picker("Language", selection: $lm.selectedCode) {
                        Text("System Default").tag("")
                        Text("English").tag("en")
                        Text("Français").tag("fr")
                        Text("Deutsch").tag("de")
                        Text("Español").tag("es")
                        Text("Italiano").tag("it")
                        Text("Português").tag("pt")
                        Text("中文").tag("zh-Hans")
                        Text("Русский").tag("ru")
                    }
                }

                Section("About") {
                    HStack {
                        Image(systemName: "camera.aperture")
                            .foregroundStyle(.blue)
                            .font(.title2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: "ND Easy").font(.headline)
                            HStack(spacing: 4) {
                                Text("Version")
                                Text(verbatim: "\(appVersion) (\(buildNumber))")
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Support") {
                    Link(destination: URL(string: AppConstants.documentationURL)!) {
                        Label("Documentation", systemImage: "book")
                    }
                    HStack {
                        Image(systemName: "envelope")
                            .foregroundStyle(.secondary)
                        Text(verbatim: AppConstants.supportEmail)
                            .foregroundStyle(.secondary)
                            .font(.callout)
                    }
                    Button {
                        let subject = "ND Easy Support"
                        let urlString = "mailto:\(AppConstants.supportEmail)?subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
                        if let url = URL(string: urlString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Contact Support", systemImage: "envelope.badge")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
