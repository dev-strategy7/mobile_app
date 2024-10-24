class EnterPriseTaxRegime {
  List<Data>? data;

  EnterPriseTaxRegime({this.data});

  EnterPriseTaxRegime.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? name;
  String? libelleRegime;
  String? codeRegime;

  Data({this.name, this.libelleRegime, this.codeRegime});

  Data.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    libelleRegime = json['libelle_regime'];
    codeRegime = json['code_regime'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['libelle_regime'] = this.libelleRegime;
    data['code_regime'] = this.codeRegime;
    return data;
  }
}
