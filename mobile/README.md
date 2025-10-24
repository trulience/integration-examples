# Echo avatar example with Swift <=> Javascript messaging

A minimal example that demonstrates how to embed a Trulience Avatar in an iOS Swift application using WKWebView.

To run the demo:

1. Start the web server in the `web` folder. This hosts a simple `index.html` file that embeds our client in an iframe and performs some setup for communicating between Swift and Javascript code.
2. Open the XCode project and run the app on a device. Note: microphone will not work on simulator devices.

The avatar loaded in this example is configured to echo back everything that gets sent to it (rather than generate an LLM response).
