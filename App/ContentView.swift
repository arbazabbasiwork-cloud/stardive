import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var session: SessionController
    @State private var showingKeys = false
    @State private var hasModelKey = Self.checkModelKey()

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                Button {
                    showingKeys = true
                } label: {
                    Label(hasModelKey ? "API Keys" : "Set API Keys", systemImage: "key.fill")
                        .font(.subheadline.weight(.medium))
                }
                .buttonStyle(.bordered)
                .tint(hasModelKey ? .secondary : .orange)
                .accessibilityIdentifier("keys-button")
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            VStack(spacing: 6) {
                Text("Stardive")
                    .font(.largeTitle.weight(.bold))
                Text(session.isRunning ? session.label : "Tap Talk, then leave the app and speak.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 8)

            LevelBar(level: session.isRunning ? session.level : 0)
                .frame(height: 6)
                .padding(.horizontal, 48)

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(session.utterances.enumerated()), id: \.offset) { _, text in
                        Text(text)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                    }
                    if session.isRunning, !session.heard.isEmpty, session.heard != session.utterances.last {
                        Text(session.heard)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                    }
                }
                .padding(.horizontal, 20)
            }

            if !session.problem.isEmpty {
                Text(session.problem)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            Button {
                Task {
                    if session.isRunning { await session.stop() } else { await session.start() }
                }
            } label: {
                Label(session.isRunning ? "Stop" : "Talk", systemImage: session.isRunning ? "stop.fill" : "waveform")
                    .font(.title3.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(session.isRunning ? .red : .blue)
            .accessibilityIdentifier("talk-button")
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $showingKeys, onDismiss: { hasModelKey = Self.checkModelKey() }) {
            KeysSheet {
                hasModelKey = Self.checkModelKey()
            }
        }
    }

    private static func checkModelKey() -> Bool {
        SecretStore.get(.openrouter) != nil
            || SecretStore.get(.cerebras) != nil
            || SecretStore.get(.gmi) != nil
    }
}

private struct KeysSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: () -> Void

    @State private var openRouter = ""
    @State private var soniox = ""
    @State private var cerebras = ""
    @State private var gmi = ""
    @State private var showAlternatives = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    KeyFieldRow(label: "OpenRouter API Key", text: $openRouter)
                } header: {
                    Text("Model Provider (Required)")
                } footer: {
                    Text("Used for DeepSeek V4.1 Flash and GPT-6.1 Terra fallback. Stored locally in the iOS Keychain.")
                }

                Section {
                    KeyFieldRow(label: "Soniox API Key (Optional)", text: $soniox)
                } header: {
                    Text("Speech Recognition")
                } footer: {
                    Text("Optional. Leave blank to use Apple on-device speech recognition.")
                }

                Section {
                    DisclosureGroup("Alternative Model Keys", isExpanded: $showAlternatives) {
                        KeyFieldRow(label: "Cerebras API Key", text: $cerebras)
                        KeyFieldRow(label: "GMI Cloud API Key", text: $gmi)
                    }
                } footer: {
                    Text("Only used when no OpenRouter key is saved.")
                }
            }
            .navigationTitle("API Keys")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveAll()
                        onSave()
                        dismiss()
                    }
                }
            }
            .onAppear {
                openRouter = SecretStore.get(.openrouter) ?? ""
                soniox = SecretStore.get(.soniox) ?? ""
                cerebras = SecretStore.get(.cerebras) ?? ""
                gmi = SecretStore.get(.gmi) ?? ""
            }
        }
    }

    private func saveAll() {
        let entries: [(SecretStore.Name, String)] = [
            (.openrouter, openRouter),
            (.soniox, soniox),
            (.cerebras, cerebras),
            (.gmi, gmi),
        ]
        for (name, raw) in entries {
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                SecretStore.remove(name)
            } else {
                SecretStore.set(trimmed, for: name)
            }
        }
    }
}

private struct KeyFieldRow: View {
    let label: String
    @Binding var text: String

    var body: some View {
        HStack {
            SecureField(label, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button("Clear") { text = "" }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .buttonStyle(.borderless)
            }
        }
    }
}

private struct LevelBar: View {
    let level: Float

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.12))
                Capsule()
                    .fill(.cyan)
                    .frame(width: max(6, proxy.size.width * CGFloat(level)))
                    .animation(.linear(duration: 0.1), value: level)
            }
        }
    }
}
