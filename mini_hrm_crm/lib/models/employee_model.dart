class Employee {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String department;
  final String designation;
  final double salary;
  final String joiningDate;
  final bool isActive;

  Employee({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.department,
    required this.designation,
    required this.salary,
    required this.joiningDate,
    required this.isActive,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'department': department,
      'designation': designation,
      'salary': salary,
      'joiningDate': joiningDate,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      department: map['department'] as String,
      designation: map['designation'] as String,
      salary: (map['salary'] as num).toDouble(),
      joiningDate: map['joiningDate'] as String,
      isActive: map['isActive'] == 1,
    );
  }
}
