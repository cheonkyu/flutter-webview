import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MyApp());
}



class WebViewExample extends StatefulWidget {
  @override
  _WebViewExampleState createState() => _WebViewExampleState();
}

class _WebViewExampleState extends State<WebViewExample> {
  late WebViewController controller;
  bool isLoading = true; // 로딩 상태를 관리할 변수 추가

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          // 페이지 로딩이 끝나면 호출됨
          onPageFinished: (String url) {
            setState(() {
              isLoading = false; // 로딩 완료! 스플래시 숨기기
            });
          },
          // 페이지 로딩이 시작되면 호출됨
          onPageStarted: (String url) {
            setState(() {
              isLoading = true; // 로딩 시작! 스플래시 보여주기
            });
          },
          // 에러 발생 시
          onWebResourceError: (WebResourceError error) {
             // 에러가 발생해도 로딩은 끝난 것으로 처리하여 화면을 보여줄 수 있습니다.
            setState(() {
              isLoading = false;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse('https://flutter.dev'));
      // ..loadRequest(Uri.parse('http://localhost:5173'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('WebView Example')),
      // Stack 위젯으로 웹뷰와 로딩 인디케이터를 겹칩니다.
      body: Stack(
        children: [
          // 1. 웹뷰
          WebViewWidget(controller: controller),

          // 2. 로딩 중일 때만 보여줄 화면 (삼항 연산자 사용)
          if (isLoading)
            Container(
              color: Colors.white, // 스플래시 배경색
              child: Center(
                child: CircularProgressIndicator(), // 동그란 로딩 아이콘
              ),
            )
        ],
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: WebViewExample()
    );
  }
}
