import SwiftUI

struct NeedInitView: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(.yellow)
            Text("Opps!").font(.title)
            Text(
                "It seems like the backend is not initialized yet. Please ask the administrator to initialize the backend before using the app."
            )
            .multilineTextAlignment(.center)
        }.padding()
    }
}
