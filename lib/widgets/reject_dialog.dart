import 'package:material_ui/material_ui.dart';

// Reject karne se pehle wajah poochta hai. Cancel karne par null wapas deta hai.
Future<String?> askRejectReason(BuildContext context) {
  final ctrl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Reject transfer?'),
      content: TextField(
        controller: ctrl,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Reason for rejecting',
          helperText: 'A reason is required',
          alignLabelWithHint: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final text = ctrl.text.trim();
            if (text.isEmpty) return;
            Navigator.pop(ctx, text);
          },
          child: const Text('Reject', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
}