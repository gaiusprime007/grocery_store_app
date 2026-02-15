class CategoryModel {
  final int? id;
  final String? name;
  final String? imageUrl;

  const CategoryModel({this.id, this.name, this.imageUrl});

  // Convert from Json
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  // convert to json
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'imageUrl': imageUrl};
  }

  // CopyWith Immutability
  CategoryModel copyWith({int? id, String? name, String? imageUrl}) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl

    );
  }
}
