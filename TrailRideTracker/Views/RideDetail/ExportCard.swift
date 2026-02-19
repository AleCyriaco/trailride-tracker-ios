import SwiftUI

struct ExportCard: View {
    let vm: RideDetailViewModel

    @State private var gpxURL: URL?
    @State private var geojsonURL: URL?
    @State private var showShareSheet = false
    @State private var shareItems: [URL] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Export", systemImage: "square.and.arrow.up")
                .font(.headline)
                .foregroundStyle(.indigo)

            HStack(spacing: 12) {
                Button {
                    if let url = vm.exportGPX() {
                        shareItems = [url]
                        showShareSheet = true
                    }
                } label: {
                    Label("GPX", systemImage: "doc.text")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primaryGreen)

                Button {
                    if let url = vm.exportGeoJSON() {
                        shareItems = [url]
                        showShareSheet = true
                    }
                } label: {
                    Label("GeoJSON", systemImage: "map")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primaryGreen)
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .sheet(isPresented: $showShareSheet) {
            if let url = shareItems.first {
                ShareLink(item: url)
            }
        }
    }
}
