class EnterPriseMainActivity {
  List<Data>? data;

  EnterPriseMainActivity({this.data});

  EnterPriseMainActivity.fromJson(Map<String, dynamic> json) {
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
  String? activityId;

  Data({this.name, this.libel, this.activityId});

  Data.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    libel = json['libel'];
    activityId = json['activity_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['libel'] = this.libel;
    data['activity_id'] = this.activityId;
    return data;
  }
}
