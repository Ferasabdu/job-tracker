import 'package:flutter/material.dart';

import '../theme.dart';
import 'job_application.dart';

/// The round colored label, for example "Interview".
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key, this.showArrow = false});
  final JobStatus status;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            status.label,
            style: TextStyle(
              color: status.color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (showArrow) Icon(Icons.expand_more, size: 16, color: status.color),
        ],
      ),
    );
  }
}

/// One application in the list. It fades in when it first appears.
class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onStatus,
  });

  final JobApplication item;
  final VoidCallback onTap;
  final ValueChanged<JobStatus> onStatus;

  @override
  Widget build(BuildContext context) {
    final letter = item.company.isEmpty
        ? '?'
        : item.company.characters.first.toUpperCase();

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCCFBF1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      letter,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.position,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          formatDate(item.appliedOn),
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<JobStatus>(
                    tooltip: 'Change status',
                    onSelected: onStatus,
                    itemBuilder: (_) => [
                      for (final s in JobStatus.values)
                        PopupMenuItem(
                          value: s,
                          child: Row(
                            children: [
                              Icon(s.icon, size: 18, color: s.color),
                              const SizedBox(width: 10),
                              Text(s.label),
                            ],
                          ),
                        ),
                    ],
                    child: StatusBadge(item.status, showArrow: true),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon, text and an optional button. Used for empty lists and errors.
class InfoView extends StatelessWidget {
  const InfoView({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.buttonLabel,
    this.onPressed,
  });

  final IconData icon;
  final String title, text;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
                color: Color(0xFFCCFBF1), shape: BoxShape.circle),
            child: Icon(icon, size: 36, color: AppColors.primary),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.text),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          if (buttonLabel != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onPressed, child: Text(buttonLabel!)),
          ],
        ],
      ),
    );
  }
}

enum DetailsAction { edit, delete }

/// The details sheet. Returns what the user chose.
Future<DetailsAction?> showDetails(BuildContext context, JobApplication item) {
  Widget row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  SelectableText(value,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.text)),
                ],
              ),
            ),
          ],
        ),
      );

  return showModalBottomSheet<DetailsAction>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 600),
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.company,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text),
                  ),
                ),
                const SizedBox(width: 12),
                StatusBadge(item.status),
              ],
            ),
            const SizedBox(height: 24),
            row(Icons.badge_outlined, 'Position', item.position),
            row(Icons.calendar_today_outlined, 'Applied on',
                formatDate(item.appliedOn)),
            if ((item.url ?? '').isNotEmpty)
              row(Icons.link, 'Job ad', item.url!),
            if ((item.notes ?? '').isNotEmpty)
              row(Icons.notes, 'Notes', item.notes!),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger),
                    onPressed: () =>
                        Navigator.pop(sheetContext, DetailsAction.delete),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () =>
                        Navigator.pop(sheetContext, DetailsAction.edit),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Asks before something important happens. True means yes.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(64, 44),
            backgroundColor: danger ? AppColors.danger : AppColors.primary,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return result ?? false;
}
