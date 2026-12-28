import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/widgets/ui_kit.dart';
import '../../../../data/models/company.dart';
import '../../../providers/company_provider.dart';
import 'package:time_trak/core/constants/app_strings.dart';

class PendingRequestCard extends StatefulWidget {
  final Company request;
  const PendingRequestCard({super.key, required this.request});

  @override
  State<PendingRequestCard> createState() => PendingRequestCardState();
}

class PendingRequestCardState extends State<PendingRequestCard> {
  final _submit = SubmitController();
  bool get _busy => _submit.isBusy;

  @override
  void dispose() {
    _submit.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    final ok = await confirmAction(
      context,
      title: AppStrings.cancelRequest2,
      message:
          'Your registration for ${widget.request.name} will be withdrawn.',
      confirmLabel: 'Cancel request',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final company = context.read<CompanyProvider>();
    final cancelled = await _submit.run(
      () => company.cancelRequest(widget.request.id),
    );
    if (!cancelled && mounted) showSnack(context, _submit.error!, error: true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _submit,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final r = widget.request;
    return SurfaceCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(
                icon: Icons.hourglass_top_rounded,
                color: AppColors.warning,
                size: 50,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name, style: context.text.titleLarge),
                    Text(
                      'Submitted ${formatDate(r.createdAt)}',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const StatusPill(
                label: AppStrings.pendingReview,
                color: AppColors.warning,
                dot: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress steps
          const Steps(
            current: 1,
            labels: ['Submitted', 'In review', 'Approved'],
          ),
          const SizedBox(height: 16),
          Text(
            'You get access to the team dashboard as soon as a platform admin approves the request. Pull to refresh or tap refresh to check.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _busy ? null : _cancel,
              child: const Text(AppStrings.cancelRequest),
            ),
          ),
        ],
      ),
    );
  }
}

class Steps extends StatelessWidget {
  final int current;
  final List<String> labels;
  const Steps({super.key, required this.current, required this.labels});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        for (final (i, label) in labels.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 5,
                  color: i < current
                      ? AppColors.primary
                      : i == current
                      ? AppColors.warning
                      : colors.surfaceAlt,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelSmall?.copyWith(
                    color: i <= current ? colors.text : colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
