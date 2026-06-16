import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int iconCode; // IconData codepoint

  @HiveField(3)
  final int colorValue; // Color value as integer

  CategoryModel({
    required this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
  });

  CategoryModel copyWith({
    String? id,
    String? name,
    int? iconCode,
    int? colorValue,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}
