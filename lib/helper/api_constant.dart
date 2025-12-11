class ApiConstant {
  static const getTokenConstant =
      "/api/method/frappe.integrations.oauth2.get_token";
  static const checkTokenValid =
      "/api/method/frappe.integrations.oauth2.introspect_token";
  static const signUpConstant =
      "/api/method/frappe.core.doctype.user.user.sign_up";
  // static const getTemplateConstant = "/api/resource/DocType/Enterprise";
  static const getTemplateConstant =
      "/api/method/frappe.desk.form.load.getdoctype";
  static const getUserDetail =
      '/api/method/frappe.auth.get_logged_user?fields="*"';
  static const getUserDetailData = '/api/resource/User/';
  static const createSurvey = '/api/resource/Enterprise';
  static const geoSpatialData =
      '/api/method/strategy_custom_app.strategy_custom_app.api.geoserver_layers.geospatial_data';
  static const cadastralParcel = '/api/resource/Cadastral Parcel';
  static const customCadastralParcelApi =
      '/api/method/strategy_custom_app.strategy_custom_app.api.custom.get_cadastral_parcels_by_user';
  // static const enterPrise='/api/resource/Enterprise';
  static const enterPrise =
      '/api/method/strategy_custom_app.strategy_custom_app.api.custom.doctype';
  static const language = '/api/resource/User/Administrator';
  static const enterPriseTaxRegime = '/api/resource/';
  static const enterPriseLegalForm = '/api/resource/Enterprise Legal Form';
  static const enterPriseMainActivity =
      '/api/resource/Enterprise Main Activity';
  static const enterPriseActivityType =
      '/api/resource/Enterprise Activity Type';
  static const getCount = '/api/method/frappe.desk.reportview.get_count';
  static const getRegionCount =
      '/api/method/strategy_custom_app.strategy_custom_app.api.custom.get_cadastral_visited_notvisited';
  static const secondaryActivities = '/api/resource/DocType/';
  static const singleCreateAndUpload =
      '/api/method/strategy_custom_app.strategy_custom_app.api.custom.doctype';
  static const geoServerLayers = '/api/resource/Municipality';
  static const regions = '/api/resource/Region';
  static const parcelNumbersList = '/api/resource/Cadastral Parcel';
  static const reportMenuData =
      '/api/method/strategy_custom_app.strategy_custom_app.api.dashboard.mobile_dashboard';
  static const mapEnterpriseStatus =
      '/api/method/strategy_custom_app.strategy_custom_app.api.custom.enterprise_with_cadastrals_v2';
  static const cadastralConductedVisited =
      '/api/method/strategy_custom_app.strategy_custom_app.api.custom.get_cadastral_parcel_user_activity';
  static const getSectionByUser='/api/method/strategy_custom_app.strategy_custom_app.api.custom.get_section_by_current_user';
  static const getSaidFilterOptions = '/api/method/strategy_custom_app.strategy_custom_app.api.dashboard.get_all_said_names';

  static getUserRole(username) => '/api/method/frappe.client.get?doctype=User&name=$username&fields=["roles"]';

  //MAPS
  static const getRoute="https://api.openrouteservice.org/v2/directions/";
  static const apiKey="eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6IjlkYzhlMGIyM2E3ZTRlZDE5YmIwYjc1ZWJkODk1M2MwIiwiaCI6Im11cm11cjY0In0=";
}
