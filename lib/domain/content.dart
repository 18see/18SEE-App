class FaqItem {
  const FaqItem({required this.id, required this.question, required this.answer, required this.sortOrder});

  final String id;
  final String question;
  final String answer;
  final int sortOrder;

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      id: json['id'] as String,
      question: (json['question'] as String?)?.trim() ?? '',
      answer: (json['answer_md'] as String?)?.trim() ?? '',
      sortOrder: json['sort_order'] is num ? (json['sort_order'] as num).toInt() : 0,
    );
  }
}

class CampusPlace {
  const CampusPlace({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.phone,
    required this.mapsUrl,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String? phone;
  final String mapsUrl;
  final int sortOrder;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'phone': phone,
      'maps_url': mapsUrl,
      'sort_order': sortOrder,
    };
  }

  factory CampusPlace.fromJson(Map<String, dynamic> json) {
    final phone = (json['phone'] as String?)?.trim() ?? '';
    return CampusPlace(
      id: json['id'] as String,
      name: (json['name'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      phone: phone.isEmpty ? null : phone,
      mapsUrl: (json['maps_url'] as String?)?.trim() ?? '',
      sortOrder: json['sort_order'] is num ? (json['sort_order'] as num).toInt() : 0,
    );
  }
}

/// Remaining seats. A capacity of 0 means the organiser has not set a limit.
int remainingSlots({required int capacity, required int registered}) {
  if (capacity <= 0) return 0;
  final value = capacity - registered;
  return value < 0 ? 0 : value;
}

class CapacityRow {
  const CapacityRow({
    required this.categoryKey,
    required this.label,
    required this.capacity,
    required this.registered,
  });

  final String categoryKey;
  final String label;
  final int capacity;
  final int registered;

  int get remaining => remainingSlots(capacity: capacity, registered: registered);
  bool get unset => capacity <= 0;
  bool get full => !unset && remaining == 0;

  factory CapacityRow.fromJson(Map<String, dynamic> json) {
    return CapacityRow(
      categoryKey: (json['category_key'] as String?)?.trim() ?? '',
      label: (json['label'] as String?)?.trim() ?? '',
      capacity: json['capacity'] is num ? (json['capacity'] as num).toInt() : 0,
      registered: json['registered_count'] is num ? (json['registered_count'] as num).toInt() : 0,
    );
  }
}
