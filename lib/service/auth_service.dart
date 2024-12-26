// import 'dart:async';
// import 'dart:collection';
//
// import 'package:app_links/app_links.dart';
// import 'package:oauth2/oauth2.dart' as oauth2;
// import 'package:REPAE/helper/api_helper.dart';
// import 'package:REPAE/helper/nav_helper.dart';
// import 'package:REPAE/helper/shared_preference_helper.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// class AuthService {
//   // OAuth 2.0 endpoints
//   late AppLinks appLinks;
//   final authorizationEndpoint = Uri.parse(
//       "${environment.hostUrl}/api/method/frappe.integrations.oauth2.authorize");
//   final tokenEndpoint = Uri.parse(
//       '${environment.hostUrl}/api/method/frappe.integrations.oauth2.get_token');
//
//   // OAuth 2.0 client credentials
//   final String identifier = '70a1960b52';
//   final String secret = 'e6766d1633';
//   final String state = '444';
//   final String scope = 'all openid';
//   final Uri redirectUrl =
//       Uri.parse('https://portail.groupstrategy7.com/callback');
//
//   oauth2.Client? _client;
//
//   /// Load credentials from storage
//   Future<oauth2.Client?> loadCredentials() async {
//     final String? credentialsFile = await _getCredentialsFile();
//
//     if (credentialsFile != null && (credentialsFile).isNotEmpty) {
//       final credentials = oauth2.Credentials.fromJson(credentialsFile);
//       _client =
//           oauth2.Client(credentials, identifier: identifier, secret: secret);
//       return _client;
//     }
//
//     return null;
//   }
//
//   /// Initiates the OAuth login process
//   Future<oauth2.Client?> login() async {
//     appLinks = AppLinks();
//
//     var grant = oauth2.AuthorizationCodeGrant(
//         identifier, authorizationEndpoint, tokenEndpoint,
//         secret: secret);
//
//     // Get the authorization URL and launch it in the browser
//     var authorizationUrl = grant.getAuthorizationUrl(redirectUrl,state: state,scopes: [scope]);
//
//     LinkedHashMap? result = await openScreen(webView,
//         args: LinkedHashMap.from(
//           {"url": authorizationUrl},
//         ));
//     if (result != null) {
//       Uri data = result["uri"];
//       // Listen for the redirect (deep link) with the authorization code
//
//       // Exchange the authorization code for an access token and return the client
//       _client = await grant.handleAuthorizationResponse(data.queryParameters);
//       await _saveCredentials(_client!.credentials);
//     }
//     return _client;
//   }
//
//   /// Refreshes the access token if the client is expired
//   Future<void> refreshToken() async {
//     if (_client != null && _client!.credentials.isExpired) {
//       _client = await oauth2.Client(
//         _client!.credentials,
//         identifier: identifier,
//         secret: secret,
//       ).refreshCredentials();
//       await _saveCredentials(_client!.credentials);
//     }
//   }
//
//   /// Logs out and clears credentials
//   Future<void> logout() async {
//     _client = null;
//     SharedPreferenceHelper().logoOut();
//   }
//
//   /// Get the currently authenticated client
//   oauth2.Client? getClient() {
//     return _client;
//   }
//
//   /// Launches a URL (for OAuth flow)
//   Future<void> _launchUrl(Uri url) async {
//     if (await canLaunchUrl(url)) {
//       await launchUrl(url, mode: LaunchMode.inAppWebView);
//     } else {
//       throw 'Could not launch $url';
//     }
//   }
//
//   /// Listen for OAuth redirect URI
//   Future<Uri> _listenForRedirect() async {
//     Completer<Uri> completer = Completer<Uri>();
//     appLinks.uriLinkStream.listen(
//       (link) {
//         if (link != null &&
//             link.toString().startsWith(redirectUrl.toString())) {
//           completer.complete(link);
//         }
//       },
//       onError: (err) {
//         completer.completeError(
//             "Error occurred while listening for the redirect URI: $err");
//       },
//     );
//     return completer.future;
//   }
//
//   /// Saves credentials to a file
//   Future<void> _saveCredentials(oauth2.Credentials credentials) async {
//     SharedPreferenceHelper().saveCredential(credentials.toJson());
//   }
//
//   /// Loads credentials from the file system
//   Future<String?> _getCredentialsFile() async {
//     var data = SharedPreferenceHelper().getCredential();
//     return data;
//   }
// }
// //class OAuth2LoginScreen extends StatefulWidget {
// //   @override
// //   _OAuth2LoginScreenState createState() => _OAuth2LoginScreenState();
// // }
// //
// // class _OAuth2LoginScreenState extends State<OAuth2LoginScreen> {
// //   final AuthService _authService = AuthService();
// //   String _accessToken = '';
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _initializeAuth();
// //   }
// //
// //   Future<void> _initializeAuth() async {
// //     // Load saved credentials
// //     var client = await _authService.loadCredentials();
// //     if (client != null) {
// //       setState(() {
// //         _accessToken = client.credentials.accessToken;
// //       });
// //     }
// //   }
// //
// //   Future<void> _login() async {
// //     var client = await _authService.login();
// //     if (client != null) {
// //       setState(() {
// //         _accessToken = client.credentials.accessToken;
// //       });
// //     }
// //   }
// //
// //   Future<void> _refreshToken() async {
// //     await _authService.refreshToken();
// //     var client = _authService.getClient();
// //     if (client != null) {
// //       setState(() {
// //         _accessToken = client.credentials.accessToken;
// //       });
// //     }
// //   }
// //
// //   Future<void> _logout() async {
// //     await _authService.logout();
// //     setState(() {
// //       _accessToken = '';
// //     });
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: Text('OAuth 2.0 Login')),
// //       body: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: <Widget>[
// //             ElevatedButton(
// //               onPressed: _login,
// //               child: Text('Login with OAuth 2.0'),
// //             ),
// //             SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: _refreshToken,
// //               child: Text('Refresh Token'),
// //             ),
// //             SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: _logout,
// //               child: Text('Logout'),
// //             ),
// //             SizedBox(height: 20),
// //             Text('Access Token:'),
// //             SizedBox(height: 10),
// //             SelectableText(_accessToken),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
