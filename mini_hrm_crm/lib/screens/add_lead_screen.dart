import 'package:flutter/material.dart';
import 'package:mini_hrm_crm/services/database_services.dart';

import '../models/lead_model.dart';

class AddLeadScreen extends StatefulWidget {
  final Lead? lead;

  const AddLeadScreen({super.key, this.lead});

  @override
  State<AddLeadScreen> createState() => _AddLeadScreenState();
}

class _AddLeadScreenState extends State<AddLeadScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final companyController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final notesController = TextEditingController();

  String source = 'Website';
  String status = 'New';

  bool isSaving = false;

  final sources = ['Website', 'Call', 'Referral'];

  final statuses = ['New', 'Contacted', 'Qualified', 'Won', 'Lost'];

  @override
  void initState() {
    super.initState();

    final lead = widget.lead;

    if (lead != null) {
      nameController.text = lead.name;
      companyController.text = lead.company;
      phoneController.text = lead.phone;
      emailController.text = lead.email;
      notesController.text = lead.notes;

      source = lead.source;
      status = lead.status;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    companyController.dispose();
    phoneController.dispose();
    emailController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> saveLead() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    try {
      final lead = Lead(
        id: widget.lead?.id,
        name: nameController.text.trim(),
        company: companyController.text.trim(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim(),
        source: source,
        status: status,
        notes: notesController.text.trim(),
      );

      if (widget.lead == null) {
        await DatabaseService.instance.addLead(lead);
      } else {
        await DatabaseService.instance.updateLead(lead);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.lead == null
                ? 'Lead added successfully'
                : 'Lead updated successfully',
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
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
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
        title: Text(widget.lead == null ? 'Add Lead' : 'Edit Lead'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              buildField(label: 'Lead Name', controller: nameController),

              buildField(label: 'Company Name', controller: companyController),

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

              DropdownButtonFormField<String>(
                value: source,
                decoration: const InputDecoration(
                  labelText: 'Lead Source',
                  border: OutlineInputBorder(),
                ),
                items: sources.map((value) {
                  return DropdownMenuItem(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    source = value!;
                  });
                },
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: status,
                decoration: const InputDecoration(
                  labelText: 'Lead Status',
                  border: OutlineInputBorder(),
                ),
                items: statuses.map((value) {
                  return DropdownMenuItem(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    status = value!;
                  });
                },
              ),

              const SizedBox(height: 15),

              buildField(
                label: 'Notes',
                controller: notesController,
                maxLines: 4,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveLead,
                  child: isSaving
                      ? const CircularProgressIndicator()
                      : Text(widget.lead == null ? 'Save Lead' : 'Update Lead'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
