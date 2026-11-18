import SwiftUI

struct ProfileView: View {
    @Environment(AuthUserStore.self) private var authUserStore

    var body: some View {
        NavigationStack {
            VStack {
                VStack {
                    Image(systemName: "person.circle")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .padding(.top, 40)
                    Text(authUserStore.username ?? "Unknown User")
                        .font(.title)
                }

                Spacer()
            }.navigationTitle("Profile")
        }
    }
}
