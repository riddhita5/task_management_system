import 'package:flutter/material.dart';
import 'package:mini_hrm_crm/services/database_services.dart';

import '../models/employee_model.dart';

class AddEmployeeScreen extends StatefulWidget {
  final Employee? employee;

  const AddEmployeeScreen({super.key, this.employee});

  @override
  State<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends State<AddEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final designationController = TextEditingController();
  final salaryController = TextEditingController();

  String department = 'IT';
  DateTime? joiningDate;
  bool isActive = true;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final employee = widget.employee;

    if (employee != null) {
      nameController.text = employee.name;
      emailController.text = employee.email;
      phoneController.text = employee.phone;
      designationController.text = employee.designation;
      salaryController.text = employee.salary.toString();

      department = employee.department;
      joiningDate = DateTime.tryParse(employee.joiningDate);
      isActive = employee.isActive;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    designationController.dispose();
    salaryController.dispose();
    super.dispose();
  }

  Future<void> selectJoiningDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: joiningDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        joiningDate = date;
      });
    }
  }

  Future<void> saveEmployee() async {
    if (!_formKey.currentState!.validate()) return;

    if (joiningDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select joining date')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final employee = Employee(
        id: widget.employee?.id,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        department: department,
        designation: designationController.text.trim(),
        salary: double.parse(salaryController.text.trim()),
        joiningDate: joiningDate!.toIso8601String().split('T')[0],
        isActive: isActive,
      );

      if (widget.employee == null) {
        await DatabaseService.instance.addEmployee(employee);
      } else {
        await DatabaseService.instance.updateEmployee(employee);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.employee == null
                ? 'Employee added successfully'
                : 'Employee updated successfully',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator:
            validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label is required';
              }
              return null;
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.employee == null ? 'Add Employee' : 'Edit Employee'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              buildField(label: 'Full Name', controller: nameController),

              buildField(
                label: 'Email',
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  }

                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value.trim())) {
                    return 'Enter a valid email';
                  }

                  return null;
                },
              ),

              buildField(
                label: 'Phone',
                controller: phoneController,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null ||
                      !RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                    return 'Enter a valid 10-digit phone number';
                  }
                  return null;
                },
              ),

              DropdownButtonFormField<String>(
                value: department,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  border: OutlineInputBorder(),
                ),
                items: ['IT', 'HR', 'Sales', 'Marketing', 'Finance'].map((
                  value,
                ) {
                  return DropdownMenuItem(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    department = value!;
                  });
                },
              ),

              const SizedBox(height: 15),

              buildField(
                label: 'Designation',
                controller: designationController,
              ),

              buildField(
                label: 'Salary',
                controller: salaryController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  final salary = double.tryParse(value ?? '');

                  if (salary == null || salary <= 0) {
                    return 'Enter a valid positive salary';
                  }
                  return null;
                },
              ),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Joining Date'),
                subtitle: Text(
                  joiningDate == null
                      ? 'Select joining date'
                      : '${joiningDate!.day}/${joiningDate!.month}/${joiningDate!.year}',
                ),
                trailing: const Icon(Icons.calendar_month),
                onTap: selectJoiningDate,
              ),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active Employee'),
                value: isActive,
                onChanged: (value) {
                  setState(() {
                    isActive = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveEmployee,
                  child: isSaving
                      ? const CircularProgressIndicator()
                      : Text(
                          widget.employee == null
                              ? 'Save Employee'
                              : 'Update Employee',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
