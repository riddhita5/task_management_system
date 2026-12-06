import 'package:flutter/material.dart';
import '../models/employee_model.dart';

class EmployeeDetailScreen extends StatelessWidget {
  final Employee employee;

  const EmployeeDetailScreen({super.key, required this.employee});

  Widget detail(String title, String value) {
    return ListTile(title: Text(title), subtitle: Text(value));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Employee Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 40,
            child: Text(
              employee.name[0].toUpperCase(),
              style: const TextStyle(fontSize: 30),
            ),
          ),
          const SizedBox(height: 15),
          Center(
            child: Text(
              employee.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          detail('Email', employee.email),
          detail('Phone', employee.phone),
          detail('Department', employee.department),
          detail('Designation', employee.designation),
          detail('Salary', '₹${employee.salary.toStringAsFixed(2)}'),
          detail('Joining Date', employee.joiningDate),
          detail('Status', employee.isActive ? 'Active' : 'Inactive'),
        ],
      ),
    );
  }
}
