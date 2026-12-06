import 'package:flutter/material.dart';
import 'package:mini_hrm_crm/services/database_services.dart';

import '../models/lead_model.dart';
import 'add_lead_screen.dart';

class LeadScreen extends StatefulWidget {
  const LeadScreen({super.key});

  @override
  State<LeadScreen> createState() => _LeadScreenState();
}

class _LeadScreenState extends State<LeadScreen> {
  List<Lead> leads = [];

  String searchText = '';
  String selectedStatus = 'All';

  bool isLoading = true;

  final statuses = ['All', 'New', 'Contacted', 'Qualified', 'Won', 'Lost'];

  @override
  void initState() {
    super.initState();
    loadLeads();
  }

  Future<void> loadLeads() async {
    final data = await DatabaseService.instance.getLeads();

    if (!mounted) return;

    setState(() {
      leads = data;
      isLoading = false;
    });
  }

  List<Lead> get filteredLeads {
    return leads.where((lead) {
      final matchesSearch =
          lead.name.toLowerCase().contains(searchText.toLowerCase()) ||
          lead.company.toLowerCase().contains(searchText.toLowerCase());

      final matchesStatus =
          selectedStatus == 'All' || lead.status == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  Future<void> openLeadForm({Lead? lead}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddLeadScreen(lead: lead)),
    );

    if (result == true) {
      loadLeads();
    }
  }

  Future<void> deleteLead(Lead lead) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Lead?'),
        content: Text('Delete ${lead.name}?'),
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
      await DatabaseService.instance.deleteLead(lead.id!);
      await loadLeads();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lead deleted successfully')),
      );
    }
  }

  Future<void> updateStatus(Lead lead, String newStatus) async {
    final updatedLead = Lead(
      id: lead.id,
      name: lead.name,
      company: lead.company,
      phone: lead.phone,
      email: lead.email,
      source: lead.source,
      status: newStatus,
      notes: lead.notes,
    );

    await DatabaseService.instance.updateLead(updatedLead);
    await loadLeads();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Lead status updated')));
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Won':
        return Colors.green;
      case 'Lost':
        return Colors.red;
      case 'Qualified':
        return Colors.blue;
      case 'Contacted':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayedLeads = filteredLeads;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRM Lead Management'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openLeadForm(),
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
                      hintText: 'Search name or company',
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
                  child: DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Filter by Status',
                      border: OutlineInputBorder(),
                    ),
                    items: statuses.map((value) {
                      return DropdownMenuItem(value: value, child: Text(value));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedStatus = value!;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 10),

                Expanded(
                  child: displayedLeads.isEmpty
                      ? const Center(child: Text('No leads found'))
                      : ListView.builder(
                          itemCount: displayedLeads.length,
                          itemBuilder: (context, index) {
                            final lead = displayedLeads[index];

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            lead.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 17,
                                            ),
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (value) {
                                            if (value == 'edit') {
                                              openLeadForm(lead: lead);
                                            } else if (value == 'delete') {
                                              deleteLead(lead);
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
                                      ],
                                    ),

                                    Text('Company: ${lead.company}'),
                                    Text('Phone: ${lead.phone}'),
                                    Text('Email: ${lead.email}'),
                                    Text('Source: ${lead.source}'),

                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor(
                                              lead.status,
                                            ).withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            lead.status,
                                            style: TextStyle(
                                              color: statusColor(lead.status),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),

                                        const Spacer(),

                                        DropdownButton<String>(
                                          value: lead.status,
                                          underline: const SizedBox(),
                                          items: statuses
                                              .where((s) => s != 'All')
                                              .map((s) {
                                                return DropdownMenuItem(
                                                  value: s,
                                                  child: Text(s),
                                                );
                                              })
                                              .toList(),
                                          onChanged: (value) {
                                            if (value != null) {
                                              updateStatus(lead, value);
                                            }
                                          },
                                        ),
                                      ],
                                    ),

                                    if (lead.notes.isNotEmpty)
                                      Text('Notes: ${lead.notes}'),
                                  ],
                                ),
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
