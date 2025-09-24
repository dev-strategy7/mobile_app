import 'env.dart';

class DevEnv extends Env {
  @override
  String hostUrl = "https://portail.groupstrategy7.com";
  // String hostUrl="https://51c129782aabee.lhr.life";

  @override
  String clientId = "iohs2fvetd";
  //   String clientId="ur451rdh7p";
  @override
  String redirectUrl = "https://portail.groupstrategy7.com/callback";
}

class ProdEnv extends Env {
  @override
  String hostUrl = "https://portail-repae.com";
  // String hostUrl="https://51c129782aabee.lhr.life";

  @override
  String clientId = "4j10ufn17e";
  //   String clientId="ur451rdh7p";
  @override
  String redirectUrl = "https://portail-repae.com/callback";
}
