class EnterPriseActivityType {
  List<Data>? data;

  EnterPriseActivityType({this.data});

  EnterPriseActivityType.fromJson(Map<String, dynamic> json) {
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
  String? libel;
  String? activityTypeId;

  Data({this.name, this.libel, this.activityTypeId});

  Data.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    libel = json['libel'];
    activityTypeId = json['activity_type_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['libel'] = this.libel;
    data['activity_type_id'] = this.activityTypeId;
    return data;
  }
}
