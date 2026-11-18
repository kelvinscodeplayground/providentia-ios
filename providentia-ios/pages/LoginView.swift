import SwiftUI

struct LoginView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Login")
                .font(.largeTitle)
                .padding()

            TextField("Username", text: .constant(""))
                .textFieldStyle(RoundedBorderTextFieldStyle())
            SecureField("Password", text: .constant(""))
                .textFieldStyle(RoundedBorderTextFieldStyle())

            Button {
            } label: {
                Text("Login")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding()

        Spacer()
    }
}
