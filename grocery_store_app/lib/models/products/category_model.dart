import 'package:equatable/equatable.dart';

/// Category — `/categories`. REWRITTEN: string id + snake_case (`image_url`),
/// plus `description` which the API provides. (Old `int id` version in git.)
class CategoryModel extends Equatable {
  final String? id;
  final String? name;
  final String? description;
  final String? imageUrl;

  const CategoryModel({this.id, this.name, this.description, this.imageUrl});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString(),
      name: json['name'] as String?,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'description': description,
    'image_url': imageUrl,
  };

  CategoryModel copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  List<Object?> get props => [id, name, description, imageUrl];
}
