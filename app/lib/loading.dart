import 'dart:async';

import 'package:flutter/material.dart';

import 'theme.dart';

/// Shows a loading card above the page. Close it with Navigator.pop(context).
void showLoading(BuildContext context) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0x66134E4A),
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: _LoadingCard()),
    ),
  );
}

class _LoadingCard extends StatefulWidget {
  const _LoadingCard();

  @override
  State<_LoadingCard> createState() => _LoadingCardState();
}

class _LoadingCardState extends State<_LoadingCard> {
  Timer? timer;
  bool slow = false;

  @override
  void initState() {
    super.initState();
    // The free server sleeps when unused, so explain a long wait.
    timer = Timer(const Duration(seconds: 5), () {
      setState(() => slow = true);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 250),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(strokeWidth: 3),
              if (slow) ...[
                const SizedBox(height: 20),
                const Text(
                  'Waking up the server.\nThis can take up to a minute.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
