import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SuggestExerciseScreen extends StatefulWidget {
  const SuggestExerciseScreen({super.key});

  @override
  State<SuggestExerciseScreen> createState() => _SuggestExerciseScreenState();
}

class _SuggestExerciseScreenState extends State<SuggestExerciseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _detailsController = TextEditingController();
  bool _openingGitHub = false;

  @override
  void dispose() {
    _nameController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _openingGitHub = true);

    final exerciseName = _nameController.text.trim();
    final details = _detailsController.text.trim();
    final uri = Uri.https(
      'github.com',
      '/ayushbhardwaj-prog/FitTrack-Pro/issues/new',
      {
        'title': 'Exercise request: $exerciseName',
        'body': [
          '## Exercise request',
          '',
          'Exercise: $exerciseName',
          if (details.isNotEmpty) ...['', '## Details', '', details],
        ].join('\n'),
      },
    );

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            opened
                ? 'Review your request on GitHub and submit it there.'
                : 'Could not open GitHub. Please try again later.',
          ),
        ),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open GitHub. Please try again later.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _openingGitHub = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Suggest an Exercise')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'What should we add?',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Share the exercise name and any helpful details. We will prepare a GitHub request for you to review and submit.',
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Exercise name',
                              hintText: 'For example, Bulgarian split squat',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Enter an exercise name.'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _detailsController,
                            minLines: 3,
                            maxLines: 6,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Details (optional)',
                              hintText:
                                  'Equipment, variation or why it would be useful',
                              alignLabelWithHint: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _openingGitHub ? null : _submit,
                              icon: _openingGitHub
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.open_in_new),
                              label: const Text('Continue to GitHub'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
