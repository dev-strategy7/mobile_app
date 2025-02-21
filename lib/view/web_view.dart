import 'dart:collection';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatefulWidget {

  WebViewScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("url")) {
        // url = args["url"];
      }
    }
  }

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  Uri url = Uri.parse("https://portail.groupstrategy7.com/api/method/frappe.integrations.oauth2.authorize?client_id=70a1960b52&state=444&response_type=code&scope=openid all&redirect_uri=https://portail.groupstrategy7.com/callback");
  // Uri url = Uri.parse("https://portail-repae.com/api/method/frappe.integrations.oauth2.authorize?client_id=4j10ufn17e&state=444&response_type=code&scope=openid all&redirect_uri=https://portail-repae.com/callback");

  bool canCancel = false;
  ValueNotifier<bool> loader = ValueNotifier(false);

  late final WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = getWebController();
    _clearCacheAndCookies();
    controller.loadRequest(url);

  }
  // Function to clear cache and cookies
  Future<void> _clearCacheAndCookies() async {
    // Clearing cookies
    controller.clearCache();
    controller.clearLocalStorage();
    final WebViewCookieManager cookieManager = WebViewCookieManager();


    await cookieManager.clearCookies();

    // Clearing cache
    if (Platform.isAndroid || Platform.isIOS) {
      controller.clearCache();  // Clears the webview cache for iOS/Android
    }
  }
  WebViewController getWebController() {
    return WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onUrlChange: (changedUrl) {
            if (changedUrl.url != null &&
                changedUrl.url!
                    .contains("callback?code=")) {
              back(
                  LinkedHashMap.from({"uri": Uri.parse(changedUrl.url ?? "")}));
            }
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint("http error:${error.description}");
          },
          onHttpError: (HttpResponseError error) {
            debugPrint("http error:$error");
          },
          onPageStarted: (url) {
            loader.value = true;
          },
          onPageFinished: (url) async {
            loader.value = false;
          },
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(
              controller: controller,
            ),
            ValueListenableBuilder(
              valueListenable: loader,
              builder: (context, bool value, _) {
                
                return Visibility(
                  visible: value,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
