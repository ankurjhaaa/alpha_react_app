import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;
import 'package:desktop_webview_window/desktop_webview_window.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Agar app Linux/Windows/MacOS (Desktop) par chal raha hai toh desktop_webview_window initialize karein
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
    if (runWebViewTitleBarWidget(args)) {
      return;
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WebView App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const WebViewScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController controller;

  // Set your desired website URL here:
  final String websiteUrl = 'https://alphagraphics.comestro.com/'; 
  
  bool isDesktop = false;

  @override
  void initState() {
    super.initState();
    
    if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
      isDesktop = true;
      _openDesktopWebview();
      return;
    }

    controller = WebViewController();
    
    // Sirf mobile apps ke liye JavaScript mode unrestricted karna
    if (!kIsWeb) {
      try {
        controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      } catch (e) {
        // Ignore
      }
    }

    controller
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(websiteUrl));
  }

  Future<void> _openDesktopWebview() async {
    final webview = await WebviewWindow.create(
      configuration: CreateConfiguration(
        windowHeight: 800,
        windowWidth: 1200,
        title: "Alpha Graphics App",
        titleBarHeight: 0, // Hides the back/forward/refresh navigation bar
      ),
    );
    webview.launch(websiteUrl);
  }

  @override
  Widget build(BuildContext context) {
    // Agar Desktop (Linux) par hai, toh ek message dikhayenge, kyunki main website nayi window me khulegi
    if (isDesktop) {
      return const Scaffold(
        body: Center(
          child: Text(
            'App loading... (Website will open in a new window)',
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    // Intercept back button to navigate history instead of exiting app, if desired.
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        
        if (await controller.canGoBack()) {
          controller.goBack();
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: WebViewWidget(controller: controller),
        ),
      ),
    );
  }
}
