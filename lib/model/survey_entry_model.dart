
import 'package:hive_flutter/hive_flutter.dart';

part 'survey_entry_model.g.dart';

@HiveType(typeId: 12) // Add a unique typeId for the class Template

class SurveyEntryModel {
  @HiveField(0)

  final List<Map<dynamic, dynamic>> data;
  @HiveField(1)

  final String? status;
  @HiveField(2)

  final String cadName;

  SurveyEntryModel( {required this.data, required this.status,required this.cadName,});

  // Convert to and from Map for Hive storage
  factory SurveyEntryModel.fromMap(Map<dynamic, dynamic> map) {
    return SurveyEntryModel(
      data: map['data'] ?? {},
      status: map['status'] ?? '',
      cadName:map['cadName']??""
    );
  }

  Map<dynamic, dynamic> toMap() {
    return {
      'data': data,
      'status': status,
      'cadName':cadName
    };
  }
}
