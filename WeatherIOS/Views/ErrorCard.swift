import SwiftUI

struct ErrorCard: View {
    let message: String

    var body: some View {
        Text(message)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.red.opacity(0.7), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
