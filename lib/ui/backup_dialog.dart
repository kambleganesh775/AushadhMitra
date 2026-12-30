import 'package:flutter/material.dart';

import 'design.dart';
import 'strings.dart';

class BackupDialog extends StatefulWidget {
  const BackupDialog({super.key, this.fileName});

  final String? fileName;

  @override
  State<BackupDialog> createState() => _BackupDialogState();
}

class _BackupDialogState extends State<BackupDialog> {
  final form = GlobalKey<FormState>();
  final password = TextEditingController();
  bool hidden = true;

  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final restore = widget.fileName != null;
    return AlertDialog(
      scrollable: true,
      title: Text(t(restore ? 'Restore backup' : 'Save backup')),
      content: Form(
          key: form,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (restore) ...[
              Text(widget.fileName!,
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              Text(t('Restore replaces all records.'),
                  style: TextStyle(color: context.warnColor)),
            ] else
              Text(t(
                  'Keep this password. You will need it to restore your records.')),
            const SizedBox(height: 20),
            TextFormField(
              controller: password,
              obscureText: hidden,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction:
                  restore ? TextInputAction.done : TextInputAction.next,
              decoration: InputDecoration(
                labelText: t('Password'),
                helperText: restore ? null : t('At least 8 characters'),
                suffixIcon: IconButton(
                  tooltip: t(hidden ? 'Show password' : 'Hide password'),
                  icon: Icon(hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => hidden = !hidden),
                ),
              ),
              validator: (value) =>
                  (value ?? '').length < 8 ? t('At least 8 characters') : null,
            ),
            if (!restore) ...[
              const SizedBox(height: 16),
              TextFormField(
                obscureText: hidden,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(labelText: t('Confirm password')),
                validator: (value) =>
                    value == password.text ? null : t('Passwords do not match'),
              ),
            ],
          ])),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(t('Cancel'))),
        FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(context, password.text);
              }
            },
            child: Text(t(restore ? 'Restore backup' : 'Choose location'))),
      ],
    );
  }
}
