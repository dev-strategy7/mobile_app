class ApiConstant {
  static const getTokenConstant =
      "/api/method/frappe.integrations.oauth2.get_token";
  static const signUpConstant =
      "/api/method/frappe.core.doctype.user.user.sign_up";
  static const getTemplateConstant = "/api/resource/DocType/Survey%20Form";
  static const getUserDetail = '/api/method/frappe.auth.get_logged_user?fields="*"';
  static const getUserDetailData = '/api/resource/User/';
  static const createSurvey = '/api/resource/Survey%20Form';
  static const getAllSurvey = '/api/resource/Survey%20Form?fields="*"';
  static const uploadFile = '/api/method/upload_file';
  static const geoSpatialData='/api/method/strategy_custom_app.strategy_custom_app.api.geoserver_layers.geospatial_data';
  static const cadastralParcel='/api/resource/Cadastral Parcel?fields=["*"]';
  // static const cadastralParcelCompleted= '/api/resource/Cadastral Parcel?fields=["*"]';
}
