class EnterPriseLegalForm {
  List<EnterPriseLegalFormData>? data;

  EnterPriseLegalForm({this.data});

  EnterPriseLegalForm.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <EnterPriseLegalFormData>[];
      json['data'].forEach((v) {
        data!.add(EnterPriseLegalFormData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class EnterPriseLegalFormData {
  String? name;
  String? libel;
  String? code;

  EnterPriseLegalFormData({this.name, this.libel, this.code});

  EnterPriseLegalFormData.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    libel = json['libel']??json['libelle_regime'];
    code = json['code'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['libel'] = libel;
    data['code'] = code;
    return data;
  }
}
