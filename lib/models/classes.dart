import 'package:json_annotation/json_annotation.dart';

part 'classes.g.dart';

@JsonSerializable()
class Classes {
  final int id;
  final String name;
  final String? logoPath;
  final int seriesId;
  final String seriesName;

  const Classes({
    required this.id,
    required this.name,
    this.logoPath,
    required this.seriesId,
    required this.seriesName,
  });

  factory Classes.fromJson(Map<String, dynamic> json) =>
      _$ClassesFromJson(json);

  Map<String, dynamic> toJson() => _$ClassesToJson(this);
  String get buttonText => name.toString(); // e.g. "Class 9"
}
// run command -> `flutter pub run build_runner build` 