import SwiftUI

struct SettingsView: View {
    @Environment(AppDependencies.self) private var deps
    @State private var viewModel: SettingsViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    settingsForm(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                if viewModel == nil {
                    viewModel = SettingsViewModel(deps: deps)
                }
                viewModel?.load()
            }
        }
    }

    @ViewBuilder
    private func settingsForm(vm: SettingsViewModel) -> some View {
        Form {
            Section("Health") {
                Toggle("Store Health Samples", isOn: Bindable(vm).storeHealthSamples)
                    .onChange(of: vm.storeHealthSamples) { _, newValue in
                        vm.save()
                    }

                HStack {
                    Text("Max HR Assumption")
                    Spacer()
                    TextField("BPM", value: Bindable(vm).maxHr, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 60)
                }
            }

            Section("GPS") {
                HStack {
                    Text("Min Accuracy (m)")
                    Spacer()
                    TextField("Meters", value: Bindable(vm).minAccuracy, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 60)
                }

                HStack {
                    Text("Auto-Stop Delay (s)")
                    Spacer()
                    TextField("Seconds", value: Bindable(vm).autoStopDelay, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 60)
                }
            }

            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
