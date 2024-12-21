
import 'env.dart';

class DevEnv extends Env {
  @override
  String hostUrl="https://portail.groupstrategy7.com";
  // String hostUrl="https://51c129782aabee.lhr.life";

  @override
  String clientId="70a1960b52";
  //   String clientId="ur451rdh7p";
  @override
  String redirectUrl="https://portail.groupstrategy7.com/callback";

}
class ProdEnv extends Env {
  @override
  String hostUrl="https://portail-repae.com";
  // String hostUrl="https://51c129782aabee.lhr.life";

  @override
  String clientId="8685c0ca3f";
  //   String clientId="ur451rdh7p";
  @override
  String redirectUrl="https://portail-repae.com/callback";

}
