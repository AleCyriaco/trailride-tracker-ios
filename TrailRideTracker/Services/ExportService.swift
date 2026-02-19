import Foundation

final class ExportService {

    // MARK: - GPX Export

    func generateGPX(detail: RideDetail) -> URL? {
        let ride = detail.ride
        let points = detail.trackPoints

        let startDate = RideFormatters.dateFromMs(ride.startTs)
        let isoFormatter = ISO8601DateFormatter()

        var xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="TrailRide Tracker" xmlns="http://www.topografix.com/GPX/1/1">
          <metadata>
            <name>\(escapeXML(ride.trailName))</name>
            <time>\(isoFormatter.string(from: startDate))</time>
          </metadata>
          <trk>
            <name>\(escapeXML(ride.trailName))</name>
            <trkseg>

        """

        for point in points {
            let ts = RideFormatters.dateFromMs(point.ts)
            xml += "      <trkpt lat=\"\(point.lat)\" lon=\"\(point.lon)\">\n"
            if let alt = point.altitude {
                xml += "        <ele>\(String(format: "%.1f", alt))</ele>\n"
            }
            xml += "        <time>\(isoFormatter.string(from: ts))</time>\n"
            xml += "      </trkpt>\n"
        }

        xml += """
            </trkseg>
          </trk>
        </gpx>
        """

        return writeToTemp(content: xml, filename: "\(sanitizeFilename(ride.trailName)).gpx")
    }

    // MARK: - GeoJSON Export

    func generateGeoJSON(detail: RideDetail) -> URL? {
        let ride = detail.ride
        let points = detail.trackPoints
        let isoFormatter = ISO8601DateFormatter()

        let coordinates: [[Double]] = points.map { p in
            if let alt = p.altitude {
                return [p.lon, p.lat, alt]
            }
            return [p.lon, p.lat]
        }

        let startDate = RideFormatters.dateFromMs(ride.startTs)
        let endDate = ride.endTs.map { RideFormatters.dateFromMs($0) }

        let feature: [String: Any] = [
            "type": "Feature",
            "properties": [
                "ride_id": ride.id ?? 0,
                "trail_name": ride.trailName,
                "start_ts": isoFormatter.string(from: startDate),
                "end_ts": endDate.map { isoFormatter.string(from: $0) } ?? NSNull(),
                "distance_meters": ride.distanceMeters
            ] as [String: Any],
            "geometry": [
                "type": "LineString",
                "coordinates": coordinates
            ] as [String: Any]
        ]

        let collection: [String: Any] = [
            "type": "FeatureCollection",
            "features": [feature]
        ]

        guard let jsonData = try? JSONSerialization.data(withJSONObject: collection, options: .prettyPrinted),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            return nil
        }

        return writeToTemp(content: jsonString, filename: "\(sanitizeFilename(ride.trailName)).geojson")
    }

    // MARK: - Helpers

    private func escapeXML(_ string: String) -> String {
        string
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&apos;")
    }

    private func sanitizeFilename(_ name: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_ "))
        return name.unicodeScalars.filter { allowed.contains($0) }.map { String($0) }.joined()
            .replacingOccurrences(of: " ", with: "_")
    }

    private func writeToTemp(content: String, filename: String) -> URL? {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(filename)
        do {
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            return nil
        }
    }
}
