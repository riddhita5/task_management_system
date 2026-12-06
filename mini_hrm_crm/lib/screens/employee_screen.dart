import 'package:flutter/material.dart';
import '../models/employee_model.dart';
import '../services/database_services.dart';
import 'add_employee_screen.dart';
import 'employee_detail_screen.dart';

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  List<Employee> employees = [];

  String searchText = '';
  String selectedDepartment = 'All';
  String selectedStatus = 'All';

  bool isLoading = true;

  final List<String> departments = [
    'All',
    'IT',
    'HR',
    'Sales',
    'Marketing',
    'Finance',
  ];

  @override
  void initState() {
    super.initState();
    loadEmployees();
  }

  Future<void> loadEmployees() async {
    final data = await DatabaseService.instance.getEmployees();

    if (!mounted) return;

    setState(() {
      employees = data;
      isLoading = false;
    });
  }

  List<Employee> get filteredEmployees {
    return employees.where((employee) {
      final matchesSearch = employee.name.toLowerCase().contains(
        searchText.toLowerCase(),
      );

      final matchesDepartment =
          selectedDepartment == 'All' ||
          employee.department == selectedDepartment;

      final matchesStatus =
          selectedStatus == 'All' ||
          (selectedStatus == 'Active' && employee.isActive) ||
          (selectedStatus == 'Inactive' && !employee.isActive);

      return matchesSearch && matchesDepartment && matchesStatus;
    }).toList();
  }

  Future<void> openForm({Employee? employee}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEmployeeScreen(employee: employee)),
    );

    if (result == true) {
      loadEmployees();
    }
  }

  Future<void> deleteEmployee(Employee employee) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee?'),
        content: Text('Delete ${employee.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseService.instance.deleteEmployee(employee.id!);
      await loadEmployees();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Employee deleted successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayedEmployees = filteredEmployees;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Management'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search employee name',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedDepartment,
                          decoration: const InputDecoration(
                            labelText: 'Department',
                            border: OutlineInputBorder(),
                          ),
                          items: departments.map((department) {
                            return DropdownMenuItem(
                              value: department,
                              child: Text(department),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedDepartment = value!;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                            border: OutlineInputBorder(),
                          ),
                          items: ['All', 'Active', 'Inactive'].map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedStatus = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                Expanded(
                  child: displayedEmployees.isEmpty
                      ? const Center(child: Text('No employees found'))
                      : ListView.builder(
                          itemCount: displayedEmployees.length,
                          itemBuilder: (context, index) {
                            final employee = displayedEmployees[index];

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text(employee.name[0].toUpperCase()),
                                ),
                                title: Text(employee.name),
                                subtitle: Text(
                                  '${employee.designation} • ${employee.department}\n${employee.email}',
                                ),
                                isThreeLine: true,
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      openForm(employee: employee);
                                    } else if (value == 'delete') {
                                      deleteEmployee(employee);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EmployeeDetailScreen(
                                        employee: employee,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
