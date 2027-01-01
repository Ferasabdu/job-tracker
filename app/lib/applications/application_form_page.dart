import 'package:flutter/material.dart';

import '../theme.dart';
import 'job_application.dart';

/// Used for both adding (item is null) and editing.
class ApplicationFormPage extends StatefulWidget {
  const ApplicationFormPage({super.key, this.item});
  final JobApplication? item;

  @override
  State<ApplicationFormPage> createState() => _ApplicationFormPageState();
}

class _ApplicationFormPageState extends State<ApplicationFormPage> {
  final formKey = GlobalKey<FormState>();
  late final company = TextEditingController(text: widget.item?.company);
  late final position = TextEditingController(text: widget.item?.position);
  late final url = TextEditingController(text: widget.item?.url);
  late final notes = TextEditingController(text: widget.item?.notes);
  late DateTime appliedOn = widget.item?.appliedOn ?? DateTime.now();
  late JobStatus status = widget.item?.status ?? JobStatus.applied;

  @override
  void dispose() {
    for (final c in [company, position, url, notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: appliedOn,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => appliedOn = picked);
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    String? optional(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    Navigator.pop(context, <String, dynamic>{
      'company': company.text.trim(),
      'position': position.text.trim(),
      'url': optional(url),
      'notes': optional(notes),
      'applied_on': isoDate(appliedOn),
      'status': status.name,
    });
  }

  String? notEmpty(String? value) =>
      (value ?? '').trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.item == null ? 'New application' : 'Edit application',
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: company,
                    validator: notEmpty,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Company',
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: position,
                    validator: notEmpty,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Position',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: pickDate,
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Applied on',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(formatDate(appliedOn)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Status',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in JobStatus.values)
                        ChoiceChip(
                          label: Text(s.label),
                          selected: status == s,
                          showCheckmark: false,
                          avatar: Icon(s.icon, size: 18, color: s.color),
                          selectedColor: s.background,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: status == s ? s.color : AppColors.border,
                          ),
                          onSelected: (_) => setState(() => status = s),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: url,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Link to the job ad (optional)',
                      prefixIcon: Icon(Icons.link),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: notes,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton(onPressed: save, child: const Text('Save')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
