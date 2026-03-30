import SwiftUI

struct EmptyStateCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "cloud.sun.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.white)

            Text("Search for a city or allow location access")
                .font(.headline)
                .multilineTextAlignment(.center)

            Text("The initial SwiftUI rebuild is in place. Radar and recent locations are still to come.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
