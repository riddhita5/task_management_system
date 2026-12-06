
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Employee Management',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const EmployeeScreen(),
    );
  }
}

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {

  // Firestore employees collection reference
  final CollectionReference<Map<String, dynamic>> employeeCollection =
  FirebaseFirestore.instance.collection('employees');

  // ADD / EDIT EMPLOYEE
  Future<void> openEmployeeForm({
    String? documentId,
    Map<String, dynamic>? employee,
  }) async {

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return EmployeeFormDialog(employee: employee);
      },
    );

    if (result == null) return;

    try {
      if (documentId == null) {
        // ADD employee
        await employeeCollection.add(result);
      } else {
        // UPDATE employee
        await employeeCollection.doc(documentId).update(result);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            documentId == null
                ? 'Employee added successfully!'
                : 'Employee updated successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // DELETE EMPLOYEE
  Future<void> deleteEmployee(String documentId) async {

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Employee'),
          content: const Text(
            'Are you sure you want to delete this employee?',
          ),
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
        );
      },
    );

    if (confirm != true) return;

    try {
      await employeeCollection.doc(documentId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Employee deleted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Management'),
        centerTitle: true,
      ),

      // READ EMPLOYEES FROM FIRESTORE
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: employeeCollection.snapshots(),

        builder: (context, snapshot) {

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final employees = snapshot.data?.docs ?? [];

          if (employees.isEmpty) {
            return const Center(
              child: Text(
                'No Employees Found',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: employees.length,

            itemBuilder: (context, index) {

              final document = employees[index];
              final data = document.data();

              final name = data['name'] ?? '';
              final email = data['email'] ?? '';
              final phone = data['phone'] ?? '';
              final role = data['role'] ?? '';
              final project = data['project'] ?? '';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      name.toString().isNotEmpty
                          ? name.toString()[0].toUpperCase()
                          : '?',
                    ),
                  ),

                  title: Text(name.toString()),

                  subtitle: Text(
                    'Email: $email\n'
                        'Phone: $phone\n'
                        'Role: $role\n'
                        'Project: $project',
                  ),

                  isThreeLine: true,

                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {

                      if (value == 'edit') {
                        openEmployeeForm(
                          documentId: document.id,
                          employee: data,
                        );
                      }

                      if (value == 'delete') {
                        deleteEmployee(document.id);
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
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => openEmployeeForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// EMPLOYEE ADD / EDIT FORM

class EmployeeFormDialog extends StatefulWidget {
  final Map<String, dynamic>? employee;

  const EmployeeFormDialog({
    super.key,
    this.employee,
  });

  @override
  State<EmployeeFormDialog> createState() =>
      _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<EmployeeFormDialog> {

  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController projectController;

  String selectedRole = 'Employee';

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.employee?['name'] ?? '',
    );

    emailController = TextEditingController(
      text: widget.employee?['email'] ?? '',
    );

    phoneController = TextEditingController(
      text: widget.employee?['phone'] ?? '',
    );

    projectController = TextEditingController(
      text: widget.employee?['project'] ?? '',
    );

    selectedRole = widget.employee?['role'] ?? 'Employee';
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    projectController.dispose();

    super.dispose();
  }

  void saveEmployee() {

    if (!formKey.currentState!.validate()) {
      return;
    }

    final employeeData = <String, dynamic>{
      'name': nameController.text.trim(),
      'email': emailController.text.trim(),
      'phone': phoneController.text.trim(),
      'role': selectedRole,
      'project': projectController.text.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    Navigator.pop(context, employeeData);
  }

  @override
  Widget build(BuildContext context) {

    final isEditing = widget.employee != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Employee' : 'Add Employee',
      ),

      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Employee Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter employee name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter email';
                  }

                  if (!value.contains('@') || !value.contains('.')) {
                    return 'Enter valid email';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter phone number';
                  }

                  if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                    return 'Enter 10 digit phone number';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Select Role',
                  border: OutlineInputBorder(),
                ),

                items: const [
                  DropdownMenuItem(
                    value: 'Admin',
                    child: Text('Admin'),
                  ),
                  DropdownMenuItem(
                    value: 'Manager',
                    child: Text('Manager'),
                  ),
                  DropdownMenuItem(
                    value: 'Employee',
                    child: Text('Employee'),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedRole = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: projectController,
                decoration: const InputDecoration(
                  labelText: 'Project Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter project name';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: saveEmployee,
          child: Text(isEditing ? 'Update' : 'Save'),
        ),
      ],
    );
  }
}
