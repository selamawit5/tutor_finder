import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tutor_finder/core/utils/initials.dart';
import 'package:tutor_finder/features/tutors/domain/ai_suggestion_service.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

/// AI tutor matching with explicit, persistent consent for Live AI.
class AiSuggestionBox extends ConsumerStatefulWidget {
  const AiSuggestionBox({super.key});

  @override
  ConsumerState<AiSuggestionBox> createState() => _AiSuggestionBoxState();
}

class _AiSuggestionBoxState extends ConsumerState<AiSuggestionBox> {
  final _problemController = TextEditingController();

  @override
  void dispose() {
    _problemController.dispose();
    super.dispose();
  }

  Future<void> _suggest() async {
    if (_problemController.text.trim().isEmpty ||
        ref.read(aiSuggestionProvider).isLoading) {
      return;
    }

    FocusScope.of(context).unfocus();

    var consent = await ref.read(aiConsentRepositoryProvider).getConsent();
    if (mounted == false) return;

    if (consent == null) {
      consent = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Choose how AI suggestions work'),
          content: const Text(
            'Live AI sends your problem description and the names of '
            'available subjects to our AI backend to generate a suggestion. '
            'Your name, email, and tutor profile information are not sent '
            'as part of this request.\n\n'
            'You can choose local suggestions instead. They use keyword '
            'matching on this device and do not send your problem to the '
            'AI backend. You can change this choice later.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Use Local'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Enable Live AI'),
            ),
          ],
        ),
      );

      if (!mounted || consent == null) return;

      await ref.read(aiConsentRepositoryProvider).setConsent(consent);
      ref.invalidate(aiConsentProvider);
    }

    if (!mounted) return;

    await ref
        .read(aiSuggestionProvider.notifier)
        .suggest(_problemController.text);
  }

  Future<void> _changeConsent(bool enabled) async {
    await ref.read(aiConsentRepositoryProvider).setConsent(enabled);
    ref.invalidate(aiConsentProvider);

    // Clear an old result so the next suggestion clearly uses the new choice.
    ref.read(aiSuggestionProvider.notifier).clear();
  }

  void _clear() {
    _problemController.clear();
    ref.read(aiSuggestionProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final suggestion = ref.watch(aiSuggestionProvider);
    final consentState = ref.watch(aiConsentProvider);
    final consent = consentState.asData?.value;
    final isLoading = suggestion.isLoading;
    final result = suggestion.hasError ? null : suggestion.value;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ask AI to Match a Tutor',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Describe what you are stuck on and we will suggest a subject '
              'and tutors who teach it.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Use Live AI'),
              subtitle: Text(
                consentState.isLoading
                    ? 'Loading your saved preference...'
                    : consent == null
                    ? 'Submit your first suggestion to choose your AI preference.'
                    : consent == true
                    ? 'Enabled. Your problem and subject names may be '
                          'sent to the AI backend.'
                    : 'Disabled. Suggestions use local keyword matching.',
              ),
              value: consent == true,
              onChanged: consentState.isLoading || consent == null
                  ? null
                  : _changeConsent,
            ),
            const SizedBox(height: 4),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _problemController,
              builder: (context, value, _) {
                final hasText = value.text.trim().isNotEmpty;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _problemController,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _suggest(),
                      decoration: InputDecoration(
                        hintText:
                            "Describe your problem (e.g., Newton's laws in "
                            'physics)',
                        suffixIcon:
                            value.text.isEmpty &&
                                result == null &&
                                !suggestion.hasError
                            ? null
                            : IconButton(
                                tooltip: 'Clear',
                                onPressed: _clear,
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: hasText && !isLoading ? _suggest : null,
                      icon: isLoading
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(
                        isLoading ? 'Finding tutors...' : 'Get AI Suggestion',
                      ),
                    ),
                  ],
                );
              },
            ),
            if (suggestion.hasError && !isLoading) ...[
              const SizedBox(height: 12),
              _SuggestionError(
                onRetry: () => ref.read(aiSuggestionProvider.notifier).retry(),
              ),
            ] else if (result != null && !isLoading) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
              if (result.source == AiSuggestionSource.local && consent == false)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Live AI is off. This suggestion uses local matching; '
                    'your problem was not sent to the AI backend.',
                  ),
                ),
              if (result.source == AiSuggestionSource.local && consent == false)
                const SizedBox(height: 8),
              _SuggestionResult(result: result),
            ],
          ],
        ),
      ),
    );
  }
}

class _SuggestionResult extends StatelessWidget {
  const _SuggestionResult({required this.result});

  final AiSuggestionResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final subjectName = result.subjectName;
    final isLive = result.source == AiSuggestionSource.live;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              avatar: Icon(Icons.auto_awesome, size: 18, color: colors.primary),
              label: const Text('AI Suggestion'),
            ),
            Chip(
              avatar: Icon(
                isLive ? Icons.cloud_done_outlined : Icons.phone_android,
                size: 18,
              ),
              label: Text(isLive ? 'Live AI' : 'Local'),
            ),
            if (subjectName != null)
              Chip(
                avatar: const Icon(Icons.menu_book_outlined, size: 18),
                label: Text(subjectName),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(result.reason, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            isLive
                ? 'Generated by Live AI. The problem description and subject '
                      'names were sent to the AI backend.'
                : 'Generated locally using keyword matching. Your problem '
                      'was not sent to the AI backend.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (result.suggestedTutors.isEmpty)
          Text(
            'No tutors teach this subject yet.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tutor in result.suggestedTutors)
                ActionChip(
                  avatar: CircleAvatar(child: Text(initialsOf(tutor.name))),
                  label: Text(
                    '${tutor.name} · ★ ${tutor.ratingAverage.toStringAsFixed(1)}',
                  ),
                  tooltip: 'View ${tutor.name}',
                  onPressed: () => context.push('/tutors/${tutor.userId}'),
                ),
            ],
          ),
      ],
    );
  }
}

class _SuggestionError extends StatelessWidget {
  const _SuggestionError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 20, color: colors.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Could not get a suggestion. Please try again.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onErrorContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: colors.onErrorContainer,
            ),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
