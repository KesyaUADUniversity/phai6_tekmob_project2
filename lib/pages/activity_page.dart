import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  final _formKey = GlobalKey<FormState>();

  final subjectController = TextEditingController();

  final titleController = TextEditingController();

  final durationController = TextEditingController();

  final notesController = TextEditingController();

  bool isLoading = false;

  Future<void> saveActivity() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      await ApiService.createActivity(
        subject: subjectController.text,
        title: titleController.text,
        duration: durationController.text,
        notes: notesController.text,
      );

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Aktivitas berhasil disimpan",
          ),
        ),
      );

      subjectController.clear();
      titleController.clear();
      durationController.clear();
      notesController.clear();
    }
  }

  Widget buildLabel(
    String title,
    bool required,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 10,
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (required)
            const Text(
              " *",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  Widget buildInput({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    bool required = true,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: required
          ? (value) {
              if (value == null || value.isEmpty) {
                return "Wajib diisi";
              }
              return null;
            }
          : null,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFF06B6D4),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Text(
                  "Add Activity",
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Catat aktivitas belajar harian",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 35),
                const Text(
                  "Target Belajar",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildLabel(
                        "Mata Kuliah",
                        true,
                      ),
                      buildInput(
                        controller: subjectController,
                        hint: "Contoh: Mobile Programming",
                      ),
                      const SizedBox(height: 20),
                      buildLabel(
                        "Judul Aktivitas",
                        true,
                      ),
                      buildInput(
                        controller: titleController,
                        hint: "Contoh: Belajar Flutter Navigation",
                      ),
                      const SizedBox(height: 20),
                      buildLabel(
                        "Durasi Belajar",
                        true,
                      ),
                      buildInput(
                        controller: durationController,
                        hint: "Contoh: 2 Jam",
                      ),
                      const SizedBox(height: 20),
                      buildLabel(
                        "Catatan",
                        false,
                      ),
                      buildInput(
                        controller: notesController,
                        hint: "Tulis catatan belajar...",
                        maxLines: 5,
                        required: false,
                      ),
                      const SizedBox(height: 25),
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: const Color(
                              0xFF06B6D4,
                            ),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: isLoading ? null : saveActivity,
                          icon: const Icon(
                            Icons.task_alt,
                          ),
                          label: Text(
                            isLoading ? "Loading..." : "Simpan Aktivitas",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
