# Flutter WebView

Flutter 웹뷰 문제 해결 이력

1. CocoaPods 설치 오류

문제 현상: gem install cocoapods 명령어 실행 시, 시스템에 기본 설치된 구버전 Ruby(2.6.10)를 사용하여 버전 호환성 오류 발생.

오류 메시지: securerandom requires Ruby version >= 3.1.0. The current ruby version is 2.6.10.210.

해결 과정:

원인 파악: Homebrew로 최신 Ruby를 설치했지만, 터미널의 실행 경로(PATH)가 시스템 기본 Ruby를 먼저 가리키고 있었음.

조치: .zshrc 설정 파일에 Homebrew Ruby 경로를 최우선으로 설정하는 export PATH="/opt/homebrew/opt/ruby/bin:$PATH" 코드를 추가.

적용: source ~/.zshrc 명령어로 변경사항을 즉시 적용하여 문제를 해결함.

2. 웹뷰 실행 시 검은 화면 발생

문제 현상: 웹뷰 코드를 작성하고 앱을 실행했으나, 웹페이지가 보이지 않고 검은 화면만 나타남.

해결 과정:

1차 진단 (권한 누락): Android와 macOS는 인터넷 사용을 위한 별도 권한이 필요함. 하지만 권한 추가 후에도 문제 지속.

2차 진단 (상세 로그 확인): WebViewController의 setNavigationDelegate를 이용해 로딩 상태 및 에러 로그를 출력하도록 코드를 수정함.

오류 확인: errorType: WebResourceErrorType.webContentProcessTerminated 로그를 확인함. 이는 macOS에서 웹 콘텐츠를 렌더링하는 프로세스가 OS에 의해 강제 종료되었음을 의미.

원인 파악: macOS 데스크톱 앱은 샌드박스 환경에서 실행되므로, 인터넷에 접속하려면 Entitlement라는 별도의 네트워크 권한 설정이 필요했음.

조치: macos/Runner/DebugProfile.entitlements와 Release.entitlements 파일에 com.apple.security.network.client 권한을 true로 추가.

최종 해결: 앱을 완전히 종료 후 flutter run -d macos로 재빌드하여 권한을 적용함으로써 웹뷰가 정상적으로 표시됨.

3. 기능 추가: 웹뷰 로딩 전 스플래시 화면 구현

요구사항: 웹페이지가 로딩되는 동안 사용자에게 빈 화면 대신 로딩 중임을 알려주는 화면을 표시하고 싶음.

해결 과정:

구조 설계: Stack 위젯을 사용해 WebViewWidget 위에 로딩 화면(CircularProgressIndicator)을 겹치도록 UI를 구성.

상태 관리: isLoading이라는 boolean 변수를 만들어 로딩 상태를 관리.

로직 구현: NavigationDelegate의 onPageStarted 콜백에서 isLoading을 true로, onPageFinished 콜백에서 false로 변경하도록 setState를 호출.

결과: isLoading 상태에 따라 로딩 화면이 동적으로 나타나고 사라지는 기능을 성공적으로 구현함
