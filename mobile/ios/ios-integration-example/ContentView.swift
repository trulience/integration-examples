import SwiftUI

struct ContentView: View {
    private let webView = WebView(url: URL(string: "http://localhost:8000")!)

    var body: some View {
        VStack {
            webView
            Button("Say Hello") {
                webView.callJavaScriptFunction(
                    functionName: "sendMessage",
                    parameter: ["message": "Hello from Swift"]
                )
            }
            .padding()
            .background(Color.white)
            .foregroundColor(.black)
            .cornerRadius(8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.edgesIgnoringSafeArea(.all))
    }
}

#Preview {
    ContentView()
}
