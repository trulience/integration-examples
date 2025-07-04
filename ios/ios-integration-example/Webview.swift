import SwiftUI
import WebKit
import UIKit
import SafariServices
import AVFoundation

class WebViewLogger: NSObject, WKScriptMessageHandler {
    var logs: [String] = []
    
    func log(_ message: String, prefix: String? = "") {
        let today = Date.now
        let formatter3 = DateFormatter()
        formatter3.dateFormat = "HH:mm:ss"
        let timestamp: String = formatter3.string(from: today)
        if let prefix = prefix {
            let loggedMessage: String = timestamp + " :: " + prefix + " :: " + message
            logs.append(loggedMessage)
            print(loggedMessage)
        } else {
            let loggedMessage: String = timestamp + " :: " + message
            logs.append(loggedMessage)
            print(loggedMessage)
        }
    }
    
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "consoleLog", let messageBody = message.body as? String {
            log(messageBody, prefix: "[WEB]")
//                print("WebView console log: \(messageBody)")
        }
    }
}

struct WebView: UIViewRepresentable {
    let logger = WebViewLogger()
    let url: URL
    
    lazy private var coordinator: Coordinator = Coordinator(self)
    
    private var webView: WKWebView
    
    init(url: URL) {
        self.url = url
        self.webView = WebView.createWebView(logger: logger, url: url)
        if #available(iOS 16.4, *) {
            webView.isInspectable = true
        }

        // register message handlers
        webView.configuration.userContentController.add(coordinator, name: "helloFromJavascript")
    }
    
    func clearCache() {
        WKWebsiteDataStore.default().removeData(ofTypes: [WKWebsiteDataTypeDiskCache, WKWebsiteDataTypeMemoryCache], modifiedSince: Date(timeIntervalSince1970: 0), completionHandler:{ }) // debug: clear cache
    }
    
    static func createWebView(logger: WebViewLogger, url: URL) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        let source = """
        var originalConsoleLog = console.log;
        console.log = function() {
            var args = Array.from(arguments).map(function(arg) {
                if (typeof arg === 'undefined') {
                    return 'undefined';
                } else if (arg === null) {
                    return 'null';
                } else if (typeof arg === 'object') {
                    try {
                        return JSON.stringify(arg);
                    } catch (error) {
                        return '[Object]';
                    }
                } else {
                    return arg.toString();
                }
            });
            window.webkit.messageHandlers.consoleLog.postMessage(args.join(' '));
            originalConsoleLog.apply(console, arguments);
        };
        
        var originalConsoleDebug = console.debug;
        console.debug = function() {
            var args = Array.from(arguments).map(function(arg) {
                if (typeof arg === 'undefined') {
                    return 'undefined';
                } else if (arg === null) {
                    return 'null';
                } else if (typeof arg === 'object') {
                    try {
                        return JSON.stringify(arg);
                    } catch (error) {
                        return '[Object]';
                    }
                } else {
                    return arg.toString();
                }
            });
            window.webkit.messageHandlers.consoleLog.postMessage(`ConsoleDebug: ${args.join(' ')}`);
            originalConsoleDebug.apply(console, arguments);
        };
        
        var originalError = console.error;
        console.error = function() {
            var args = Array.from(arguments).map(function(arg) {
                if (typeof arg === 'undefined') {
                    return 'undefined';
                } else if (arg === null) {
                    return 'null';
                } else if (typeof arg === 'object') {
                    try {
                        return JSON.stringify(arg);
                    } catch (error) {
                        return '[Object]';
                    }
                } else {
                    return arg.toString();
                }
            });
            window.webkit.messageHandlers.consoleLog.postMessage(`ConsoleError: ${args.join(' ')}`);
            originalError.apply(console, arguments);
        };
        """
        let userScript = WKUserScript(source: source, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        configuration.userContentController.addUserScript(userScript)
        configuration.userContentController.add(logger, name: "consoleLog")
        
        configuration.allowsInlineMediaPlayback = true
        configuration.suppressesIncrementalRendering = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        
        let pref = WKWebpagePreferences.init()
        pref.allowsContentJavaScript = true
        pref.preferredContentMode = .mobile
        configuration.defaultWebpagePreferences = pref
        let webView = WKWebView(frame: .zero, configuration: configuration)
        
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: url))
        webView.isOpaque = false // fixes white background flash
        
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, options: [.defaultToSpeaker, .allowBluetooth])
            try AVAudioSession.sharedInstance().setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Failed to set audio session category.")
        }

        
        return webView
    }
    
    func communicateSafeAreaBounds(bounds: UIEdgeInsets) {
        let arg: [String: Any] = [
            "top": bounds.top,
            "bottom": bounds.bottom
        ]
        print("arg: \(arg)")
        callJavaScriptFunction(functionName: "eventNativeSafeAreaBoundsUpdated", parameter: arg)
    }
    
    func reload() {
        webView.load(URLRequest(url: url))
    }
    
    func dismissWebView() {
        self.webView.pauseAllMediaPlayback()
    }
    
    func makeUIView(context: Context) -> WKWebView {
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.uiDelegate = context.coordinator
        webView.navigationDelegate = context.coordinator
        return webView
    }
    
    func sendNotificationUpdateToReact(enabled: Bool, timeScheduledAt: String, permissionGranted: Bool) {
        let arg: [String: Any] = [
            "enabled": enabled,
            "timeScheduledAt": timeScheduledAt,
            "permissionGranted": permissionGranted
        ]
        print("arg: \(arg)")
        callJavaScriptFunction(functionName: "eventNativeNotificationSettingsUpdated", parameter: arg)
    }
    
    func redraw() {
        callJavaScriptFunction(functionName: "redraw")
    }
    
    func callJavaScriptFunction(functionName: String, parameter: Any? = nil) {
        var script: String
        
        if let param = parameter {
            if let jsonData = try? JSONSerialization.data(withJSONObject: param, options: .fragmentsAllowed),
               let jsonString = String(data: jsonData, encoding: .utf8) {
                script = "window?.NativeBridge?.\(functionName)(\(jsonString));"
            } else {
                print("Error serializing JSON")
                return
            }
        } else {
            script = "window?.NativeBridge?.\(functionName)();"
        }
        logger.log(script, prefix: "[NATIVE]");
        webView.evaluateJavaScript(script) { (result, error) in
            if let error = error {
                print("Error calling JavaScript function: \(error)")
            }
            print("Result \(result ?? "None")")
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

class Coordinator: NSObject, WKScriptMessageHandler, WKUIDelegate, WKNavigationDelegate {
    var parent: WebView
    var safariViewController: SFSafariViewController?
    var safariURL: URL?
    
    init(_ parent: WebView) {
        self.parent = parent
    }
    
    func findTopViewController() -> UIViewController? {
        let keyWindow = UIApplication.shared.connectedScenes
            .filter { $0.activationState == .foregroundActive }
            .map { $0 as? UIWindowScene }
            .compactMap { $0 }
            .first?.windows
            .filter { $0.isKeyWindow }
            .first
        
        var topController = keyWindow?.rootViewController
        
        while let presentedViewController = topController?.presentedViewController {
            topController = presentedViewController
        }
        
        return topController
    }
    
    func dismissSafari() {
        safariViewController?.dismiss(animated: true)
    }
    
    @objc func openSafariView() {
        //        guard let parentVC = parent.parentController, let safariURL = safariURL else { return }
        guard let parentVC = findTopViewController(), let safariURL = safariURL else { return }
        
        // Initialize and present Safari View Controller
        var configuration = SFSafariViewController.Configuration()
        //        configuration.
        safariViewController = SFSafariViewController(url: safariURL, configuration: configuration)
        safariViewController?.delegate = self
        if let safariVC = safariViewController {
            let containerVC = UIViewController()
            containerVC.addChild(safariVC)
            safariVC.view.autoresizingMask = [ .flexibleWidth, .flexibleHeight ]
            safariVC.view.frame = containerVC.view.frame
            containerVC.view.addSubview(safariVC.view)
            safariVC.didMove(toParent: containerVC)
            
            parentVC.present(containerVC, animated: true, completion: nil)
        }
    }
    
    func webView(_ webView: WKWebView, decideMediaCapturePermissionsFor origin: WKSecurityOrigin,
                 initiatedBy frame: WKFrameInfo, type: WKMediaCaptureType) async -> WKPermissionDecision {
        return .grant
    }
    
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        // listen for messages from javascript and handle them here
        parent.logger.log("userContentController: \(message.name) \(message.body)", prefix: "[NATIVE]")
        if message.name == "helloFromJavascript" {
            print("Type of message.body: \(type(of: message.body))") // Debugging: print the type of message.body
            // Check if the body is a string
            if let messageString = message.body as? String {
                // Convert the JSON string to Data
                if let data = messageString.data(using: .utf8) {
                    do {
                        // Deserialize the JSON data into a dictionary
                        if let messageBody = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                            // Extract variables
                            if let text = messageBody["text"] as? String {
                                print("helloFromJavascript text: \(text)")
                                
                            }
                        }
                    } catch {
                        print("Failed to deserialize JSON: \(error)")
                    }
                }
            } else {
                print("Message body is not a string")
            }

        }
    }
}

extension Coordinator: SFSafariViewControllerDelegate {
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true, completion: nil)
    }
}
