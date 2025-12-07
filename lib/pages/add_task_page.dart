import 'package:flutter/material.dart';

import '../models/task.dart';

/// StatefulWidget: Halaman Tambah Tugas (form) - memiliki validation dan Hero for FAB
class AddTaskPage extends StatefulWidget {
  AddTaskPage({Key? key}) : super(key: key);

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  bool _autoValidate = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autoValidate = true);
      return;
    }

    final newTask = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
    );

    Navigator.of(context).pop(newTask);
  }

  @override
  Widget build(BuildContext context) {
    // Keep responsive padding for landscape/portrait
    final mq = MediaQuery.of(context);
    final isLandscape = mq.orientation == Orientation.landscape;
    final sidePadding = isLandscape ? 32.0 : 16.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Tugas'),
      ),
      // Hero container to match FAB
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(sidePadding, 20, sidePadding, 20 + mq.viewInsets.bottom),
          child: Column(
            children: [
              Hero(
                tag: 'addTaskFab',
                child: Material(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(40),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: Colors.white),
                        const SizedBox(width: 8),
                        Text('Buat Tugas Baru', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Form(
                key: _formKey,
                autovalidateMode: _autoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleCtrl,
                      textInputAction: TextInputAction.next,
                      maxLength: 60,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Judul wajib diisi';
                        if (v.trim().length < 3) return 'Judul terlalu pendek';
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Judul',
                        hintText: 'Contoh: Belanja bahan kue',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 4,
                      minLines: 2,
                      textInputAction: TextInputAction.done,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Deskripsi wajib diisi';
                        if (v.trim().length < 5) return 'Deskripsi terlalu singkat';
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                        hintText: 'Deskripsikan tugas lebih rinci',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _submit,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Text('Simpan'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}