import 'package:flutter/material.dart';
import 'package:task_management_system/add_employee.dart';

import 'models.dart';

class EmployeeListscreen extends StatefulWidget {
  const EmployeeListscreen({super.key});

  @override
  State<EmployeeListscreen> createState() => _EmployeeListscreenState();
}

class _EmployeeListscreenState extends State<EmployeeListscreen> {


 List<Employee> employees = [];

 void deleteEmployee(int index) {
   setState(() {
     employees.removeAt(index);
   });
 }

 void addEmployee(Employee employee) {
   setState(() {
     employees.add(employee);
   });
 }

 void editEmployee(int index, Employee employee) {
   setState(() {
     employees[index] = employee;
   });
 }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Employee List',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue,
      ),

      body: employees.isEmpty
          ? const Center(
        child: Text('No employees found.',
          style: TextStyle(fontSize: 18),
        ),
      )
          : ListView.builder(
          itemCount: employees.length,
          itemBuilder: (context, index) {
            final employee = employees[index];

            return Card(
              margin: EdgeInsets.all(10),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(employee.name[0].toUpperCase()),
                ),

                title: Text(employee.name),
                subtitle: Text(
                  '${employee.email}\n${employee.phone}',
                ),

                isThreeLine: true,
                trailing: PopupMenuButton<String>
                  (
                  onSelected: (value) async {
                    if (value == 'delete') {
                      deleteEmployee(index);
                    }

                    if (value == 'edit') {
                      final updatedEmployee = await Navigator.push<Employee>(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AddEmployeeScreen(
                                  employee: employee),
                        ),
                      );
                      if (updatedEmployee != null) {
                        editEmployee(index, updatedEmployee);
                      }
                    }
                  },
                  itemBuilder: (context) =>
                  [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text("Edit"),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text("Delete"),
                    ),
                  ],
                ),
              ),
            );
          }
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newEmployee = await Navigator.push<Employee>(
            context,
            MaterialPageRoute(
              builder: (context) => AddEmployeeScreen(),
            ),
          );
          if (newEmployee != null) {
            addEmployee(newEmployee);
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
  }

