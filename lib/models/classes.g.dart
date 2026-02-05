// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'classes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Classes _$ClassesFromJson(Map<String, dynamic> json) => Classes(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  logoPath: json['logoPath'] as String?,
  seriesId: (json['seriesId'] as num).toInt(),
  seriesName: json['seriesName'] as String,
);

Map<String, dynamic> _$ClassesToJson(Classes instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'logoPath': instance.logoPath,
  'seriesId': instance.seriesId,
  'seriesName': instance.seriesName,
};
