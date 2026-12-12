import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:share_plus/share_plus.dart';

import 'package:intl/intl.dart';

import '../../../../data/conference_repository.dart';
import '../../../../domain/conference_calendar.dart';
import '../../../core/page_body.dart';
import '../view_models/scan_view_model.dart';
import 'attendance_day_bar.dart';
import 'scan_result_card.dart';

class ScanView extends StatefulWidget {
  const ScanView({super.key, required this.viewModel, required this.canPreview});

  final ScanViewModel viewModel;
  final bool canPreview;

  @override
  State<ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends State<ScanView> {
  final _manual = TextEditingController();
  var _handled = '';

  @override
  void initState() {
    super.initState();
    widget.viewModel.loadSettings();
  }

  @override
  void dispose() {
    _manual.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        final participant = model.markFor(ScanPerson.participant);
        return PageBody(
          maxWidth: 880,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text('Confirm attendance', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Scan the QR on the confirmation or in the participant’s app. Each person uses their own 18SEE registration number.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: model.countsBoard,
                builder: (context, _) {
                  final counts = model.countsBoard.counts;
                  final updated = model.countsBoard.updatedAt;
                  final format = DateFormat('h:mm a');
                  final dayCounts = switch (model.activity.dayGroup) {
                    ScanDayGroup.physical => const [ScanActivity.onsiteRegistration],
                    ScanDayGroup.pendrive => const [ScanActivity.pendrive],
                    ScanDayGroup.certificate => const [ScanActivity.certificate],
                    _ => [ScanActivity.onsiteRegistration, ...model.activity.dayGroup.activities],
                  };
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (counts.isNotEmpty || updated != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final act in dayCounts)
                                Chip(
                                  label: Text('${act.label}: ${counts[act.storageValue] ?? 0}'),
                                ),
                              if (updated != null) Chip(label: Text('Updated ${format.format(updated)}')),
                            ],
                          ),
                        ),
                      AttendanceDayBar(
                        now: model.now,
                        preview: model.preview,
                        selected: model.activity,
                        counts: counts,
                        onSelected: model.chooseActivity,
                      ),
                    ],
                  );
                },
              ),
              if (widget.canPreview) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Preview all days'),
                  subtitle: const Text('For a managing organiser, before 9 December 2026.'),
                  value: model.preview,
                  onChanged: model.setPreview,
                ),
              ],
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 240,
                  child: MobileScanner(
                    onDetect: (capture) async {
                      final raw = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
                      if (raw == null || raw == _handled || model.working) return;
                      final accepted = await model.lookup(raw);
                      // Only latch a good parse so a bad phone-screen read can be retried.
                      if (accepted) {
                        _handled = raw;
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('manual-code'),
                controller: _manual,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Or type the code',
                  hintText: '18SEE-4821 or Day1_Breakfast_001',
                ),
                onSubmitted: model.lookup,
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: model.working ? null : () => model.lookup(_manual.text),
                child: Text(model.working ? 'Checking…' : 'Look up'),
              ),
              if (model.error != null) ...[
                const SizedBox(height: 12),
                Text(model.error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              if (model.couponResult != null) ...[
                const SizedBox(height: 16),
                _CouponResultCard(
                  result: model.couponResult!,
                  working: model.working,
                  onRedeem: model.redeemActiveCoupon,
                ),
              ],
              if (participant != null && model.profile != null) ...[
                const SizedBox(height: 16),
                ScanResultCard(
                  code: model.profile!.participantCode,
                  affiliation: model.profile!.affiliation,
                  category: model.profile!.category,
                  activity: model.activity,
                  foodPreference: model.profile!.foodPreference,
                  participant: participant,
                  alert: model.alert,
                  onMark: model.mark,
                ),
              ],
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  final files = await model.exportCsv();
                  if (files == null || files.isEmpty || !context.mounted) return;
                  await SharePlus.instance.share(
                    ShareParams(
                      files: [
                        for (final file in files)
                          XFile.fromData(
                            Uint8List.fromList(utf8.encode(file.contents)),
                            mimeType: 'text/csv',
                            name: file.fileName,
                          ),
                      ],
                      fileNameOverrides: [for (final file in files) file.fileName],
                      subject: '18SEE attendance',
                    ),
                  );
                },
                icon: const Icon(Icons.download_outlined),
                label: const Text('Export attendance CSV'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CouponResultCard extends StatelessWidget {
  const _CouponResultCard({
    required this.result,
    required this.working,
    required this.onRedeem,
  });

  final CouponRedemptionResult result;
  final bool working;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = result.status;
    final bg = switch (status) {
      CouponStatus.alreadyUsed => theme.colorScheme.errorContainer,
      CouponStatus.redeemed => Colors.green.shade50,
      CouponStatus.valid => theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
    };
    final fg = switch (status) {
      CouponStatus.alreadyUsed => theme.colorScheme.onErrorContainer,
      CouponStatus.redeemed => Colors.green.shade900,
      CouponStatus.valid => theme.colorScheme.onSurface,
    };
    final border = switch (status) {
      CouponStatus.alreadyUsed => theme.colorScheme.error,
      CouponStatus.redeemed => Colors.green.shade600,
      CouponStatus.valid => theme.colorScheme.primary,
    };
    final icon = switch (status) {
      CouponStatus.alreadyUsed => Icons.block_outlined,
      CouponStatus.redeemed => Icons.check_circle_outline,
      CouponStatus.valid => Icons.confirmation_number_outlined,
    };
    final title = switch (status) {
      CouponStatus.alreadyUsed => 'Coupon already used',
      CouponStatus.redeemed => 'Valid meal coupon — Redeemed',
      CouponStatus.valid => 'Valid meal coupon — Ready to redeem',
    };
    final timeFormat = DateFormat('d MMM, h:mm a');
    final when = result.redeemedAt == null ? '' : ' at ${timeFormat.format(result.redeemedAt!)}';
    final who = (result.redeemedByName ?? '').trim().isEmpty ? '' : ' by ${result.redeemedByName}';
    final subtitle = switch (status) {
      CouponStatus.alreadyUsed => 'This coupon was already scanned$when$who and cannot be reused.',
      CouponStatus.redeemed => 'Marked as used$when. It can no longer be scanned again.',
      CouponStatus.valid => 'Not used yet. Tap Redeem coupon to mark it as used.',
    };

    return Card(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: fg, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${result.code}  ·  ${result.activity.label}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(color: fg),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (status == CouponStatus.valid) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: working ? null : onRedeem,
                  icon: const Icon(Icons.check_outlined),
                  label: Text(working ? 'Redeeming…' : 'Redeem coupon'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
