import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class EditTaskPage extends StatefulWidget {
  final String docId;
  final String currentTitle;
  final String currentDescription;
  final String currentPriority;
  final DateTime currentDueDate;

  const EditTaskPage({
    super.key,
    required this.docId,
    required this.currentTitle,
    required this.currentDescription,
    required this.currentPriority,
    required this.currentDueDate,
  });

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  final firestoreService = FirestoreService();

  late String selectedPriority;
  late DateTime selectedDate;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.currentTitle);
    descriptionController =
        TextEditingController(text: widget.currentDescription);
    selectedPriority = widget.currentPriority;
    selectedDate = widget.currentDueDate;
  }

  void pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  void updateTask() async {
    if (titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    await firestoreService.updateTask(
      widget.docId,
      titleController.text.trim(),
      descriptionController.text.trim(),
      selectedPriority,
      selectedDate,
    );

    if (mounted) {
      setState(() => isLoading = false);
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}";

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Task")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.edit_note,
              size: 90,
              color: Color(0xFF6C63FF),
            ),
            const SizedBox(height: 20),
            const Text(
              "Update Your Task",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Task Title",
                prefixIcon: Icon(Icons.title),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Task Description",
                prefixIcon: Icon(Icons.description_outlined),
              ),
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<String>(
              value: selectedPriority,
              decoration: const InputDecoration(
                labelText: "Priority",
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: const [
                DropdownMenuItem(value: "Low", child: Text("Low")),
                DropdownMenuItem(value: "Medium", child: Text("Medium")),
                DropdownMenuItem(value: "High", child: Text("High")),
              ],
              onChanged: (value) {
                setState(() {
                  selectedPriority = value!;
                });
              },
            ),

            const SizedBox(height: 18),

            InkWell(
              onTap: pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: "Due Date",
                  prefixIcon: Icon(Icons.calendar_month_outlined),
                ),
                child: Text(dateText),
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: isLoading ? null : updateTask,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Update Task"),
            ),
          ],
        ),
      ),
    );
  }
}