import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:student_firebase_test/widgets/custom_text_field.dart';
class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _rollController = TextEditingController();
  final TextEditingController _deptController = TextEditingController();

  final _formKey = GlobalKey<FormState>();


  Future<void> _saveStudentData() async {
    if (_formKey.currentState!.validate()) {
      final String name = _nameController.text.trim();
      final String roll = _rollController.text.trim();
      final String department = _deptController.text.trim();

      try {

        _nameController.clear();
        _rollController.clear();
        _deptController.clear();


        setState(() {});


        await FirebaseFirestore.instance.collection('students').add({
          'name': name,
          'roll': roll,
          'department': department, // Bonus Task
          'createdAt': FieldValue.serverTimestamp(),
        });


        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Student Data Saved Successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }


  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _deptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Firebase Test'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- UI Design Section (Task 4) ---
              // --- UI Design Section (Task 4) ---
              CustomTextField(
                controller: _nameController,
                labelText: 'Student Name',
                prefixIcon: Icons.person,
                validationMessage: 'Please enter name',
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _rollController,
                labelText: 'Student Roll',
                prefixIcon: Icons.numbers,
                validationMessage: 'Please enter roll',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),

// Bonus Task TextField
              CustomTextField(
                controller: _deptController,
                labelText: 'Department',
                prefixIcon: Icons.school,
                validationMessage: 'Please enter department',
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saveStudentData,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save Student', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Saved Records:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),

              // --- Real-time Data Display Section (Task 3) ---
              Expanded(
                child: StreamBuilder<QuerySnapshot>(

                  stream: FirebaseFirestore.instance
                      .collection('students')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(child: Text('Something went wrong'));
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final data = snapshot.data!.docs;

                    if (data.isEmpty) {
                      return const Center(child: Text('No student records found.'));
                    }

                    return ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        var student = data[index].data() as Map<String, dynamic>;


                        String name = student['name'] ?? '';
                        String roll = student['roll'] ?? '';
                        String dept = student['department'] ?? 'N/A';

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          elevation: 2,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade100,
                              child: Text(roll),
                            ),
                            title: Text(
                              'Name: $name',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text('Roll: $roll | Department: $dept'),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}