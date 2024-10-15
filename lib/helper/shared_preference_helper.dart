
import 'package:shared_preferences/shared_preferences.dart';


class SharedPreferenceHelper {
  SharedPreferenceHelper._privateConstructor();

  static final SharedPreferenceHelper _instance =
      SharedPreferenceHelper._privateConstructor();

  factory SharedPreferenceHelper() {
    return _instance;
  }

  static SharedPreferences? _preferences;

  static Future<void> init() async {
    _preferences ??= await SharedPreferences.getInstance();
  }

  final String _userData = "userData";
  final String _authToken = "authToken";
  final String _refreshToken = "refreshToken";
  final String _fcmToken = "fcmToken";
  final String _roomId = "roomId";
  final String _credential = "credential";

  Future<void> clearSecuredStorage() async {
    await _preferences?.clear();
  }

  Future<void> setUserData(String value) async {
    await _preferences?.setString(_userData, value);
  }



  Future<void> setToken(String value) async {
    await _preferences?.setString(_authToken, value);
  }

  Future<String> getToken() async{
    return  _preferences?.getString(_authToken) ?? "";
  }

  Future<void> setRefreshToken(String value) async {
    await _preferences?.setString(_refreshToken, value);
  }

  logout(){
    _preferences?.remove(_authToken);
    _preferences?.remove(_refreshToken);
    _preferences?.clear();
  }

  String getRefreshToken() {
    return _preferences?.getString(_refreshToken) ?? "";
  }

  void logoOut() async {
    await _preferences?.clear();
  }

  Future<void> setFCMToken(String value) async {
    await _preferences?.setString(_fcmToken, value);
  }

  String getFCMToken() {
    return _preferences?.getString(_fcmToken) ?? "";
  }

  Future<void> setRoomId(String value) async {
    await init();
    await _preferences?.setString(_roomId, value);
  }

  String getRoomId() {
    return _preferences?.getString(_roomId) ?? "";
  }
  Future<bool>? removeRoomId() {
    return _preferences?.remove(_roomId);
  }
  Future<void> saveCredential(String value) async {
    await init();
    await _preferences?.setString(_credential, value);
  }
  Future<String?> getCredential() async {

     return _preferences?.getString(_credential);
  }

}
