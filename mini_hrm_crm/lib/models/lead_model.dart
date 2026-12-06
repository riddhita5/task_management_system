class Lead {
  final int? id;
  final String name;
  final String company;
  final String phone;
  final String email;
  final String source;
  final String status;
  final String notes;

  Lead({
    this.id,
    required this.name,
    required this.company,
    required this.phone,
    required this.email,
    required this.source,
    required this.status,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'company': company,
      'phone': phone,
      'email': email,
      'source': source,
      'status': status,
      'notes': notes,
    };
  }

  factory Lead.fromMap(Map<String, dynamic> map) {
    return Lead(
      id: map['id'] as int?,
      name: map['name'] as String,
      company: map['company'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      source: map['source'] as String,
      status: map['status'] as String,
      notes: map['notes'] as String,
    );
  }
}
