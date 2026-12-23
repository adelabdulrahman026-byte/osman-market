import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/ui.dart';
import 'safety_monitor.dart';
import 'safety_service.dart';
import 'safety_status.dart';

const String kDriverAmbulanceNumber = '123';
const String kDriverTrafficPoliceNumber = '128';

/// One of the two calm answers: a short pill with the icon inline, so the pair
/// reads as one either-or choice rather than two blocks.
class _SafetyPill extends StatelessWidget {
  const _SafetyPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: .3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The check-in itself: a sheet that comes up over whatever the driver is
/// looking at, with the map still visible above it.
///
/// It has exactly three answers. There is no way to put it away without
/// answering: the sheet cannot be dragged down, tapping outside does nothing,
/// and the back gesture is swallowed. The two minute window therefore always
/// runs, which is what makes the escalation real.
class SafetyCheckInSheet extends StatefulWidget {
  const SafetyCheckInSheet({
    super.key,
    required this.monitor,
    required this.trigger,
    required this.onAnswer,
    required this.onEmergencyCall,
    required this.onCallSupervisor,
    required this.onRetry,
    required this.onTraffic,
    this.onTrafficPoliceCall,
  });

  final DriverSafetyMonitor monitor;
  final SafetyTrigger trigger;
  final void Function(SafetyAnswer answer) onAnswer;
  final Future<void> Function() onEmergencyCall;
  final Future<void> Function() onCallSupervisor;

  /// The traffic police line, offered under the ambulance band. Null hides it.
  final Future<void> Function()? onTrafficPoliceCall;
  final VoidCallback onRetry;
  final VoidCallback onTraffic;

  @override
  State<SafetyCheckInSheet> createState() => _SafetyCheckInSheetState();
}

class _SafetyCheckInSheetState extends State<SafetyCheckInSheet> {
  Timer? _ticker;
  bool _calling = false;

  @override
  void initState() {
    super.initState();
    // Rebuild the moment the escalation state changes: the status line must
    // switch from «جاري» to «تم» (or to the failure line) as soon as the
    // server answers, not on the next clock tick.
    DriverSafetyService.instance.addListener(_refresh);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    DriverSafetyService.instance.removeListener(_refresh);
    _ticker?.cancel();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _callEmergency() async {
    if (_calling) return;
    setState(() => _calling = true);
    await widget.onEmergencyCall();
    if (!mounted) return;
    widget.onAnswer(SafetyAnswer.emergencyCall);
  }

  Color _toneColor(SafetyStatusTone tone) => switch (tone) {
        SafetyStatusTone.ok => kMint,
        SafetyStatusTone.pending => kBlue,
        SafetyStatusTone.error => kRose,
        SafetyStatusTone.neutral => kMuted,
      };

  IconData _toneIcon(SafetyStatusTone tone) => switch (tone) {
        SafetyStatusTone.ok => Icons.check_circle_rounded,
        SafetyStatusTone.pending => Icons.cloud_upload_rounded,
        SafetyStatusTone.error => Icons.error_rounded,
        SafetyStatusTone.neutral => Icons.timer_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final service = DriverSafetyService.instance;
    final impact = widget.trigger == SafetyTrigger.impact;
    final line = safetyStatusLine(
      escalation: service.escalation,
      remaining: widget.monitor.answerSecondsLeft == null
          ? null
          : Duration(seconds: widget.monitor.answerSecondsLeft!),
      sentAt: service.escalatedAt,
      recorded: service.recorded,
    );
    final failed = service.escalation == SafetyEscalation.failed;
    final tone = _toneColor(line.tone);

    return PopScope(
      canPop: false,
      child: Container(
        decoration: const BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kLine,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // The driver illustration. 140 px keeps the whole sheet under
              // ~480 dp, so a 640 dp phone still shows the headline, the status
              // line and all three buttons without scrolling.
              Center(
                child: Image.asset(
                  'assets/safety_checkin.png',
                  height: 140,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'هل أنت بخير؟',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: kInk,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                impact
                    ? 'حسّينا بارتطام أو فرملة قوية وإنت في نص التوصيلة. طمنّا عليك.'
                    : 'الموبايل مفيش منه حركة أكتر من ٥ دقايق وإنت في نص التوصيلة. طمنّا عليك.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kMuted,
                  fontSize: 12.5,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: tone.withValues(alpha: .22)),
                ),
                child: Row(
                  children: [
                    Icon(_toneIcon(line.tone), color: tone, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.text,
                            style: TextStyle(
                              color: tone,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                          if (line.note != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                line.note!,
                                style: const TextStyle(
                                  color: kMuted,
                                  fontSize: 10.5,
                                  height: 1.4,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!impact && widget.monitor.usedTimerFallback) ...[
                const SizedBox(height: 6),
                const Text(
                  'مفيش إشارة GPS — التنبيه ده على الوقت مش على الحركة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10.5, color: kMuted),
                ),
              ],
              if (failed) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (service.supervisorPhone != null)
                      Expanded(
                        child: SoftButton(
                          label: 'اتصل بالمشرف',
                          icon: Icons.support_agent_rounded,
                          color: kRose,
                          expand: true,
                          onTap: () => widget.onCallSupervisor(),
                        ),
                      ),
                    if (service.supervisorPhone != null)
                      const SizedBox(width: 8),
                    Expanded(
                      child: SoftButton(
                        label: 'حاول تاني',
                        icon: Icons.refresh_rounded,
                        color: kBlue,
                        expand: true,
                        onTap: widget.onRetry,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              // Emergency leads: a flat full-width band with the handset at the
              // far edge, so it reads as the one thing to press in an emergency.
              PressableScale(
                onTap: _calling ? null : _callEmergency,
                child: Container(
                  height: 62,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: kRoseGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _calling
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.call_rounded,
                              color: Colors.white, size: 20),
                      const Spacer(),
                      Text(
                        'اتصل بالإسعاف $kDriverAmbulanceNumber',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
              if (widget.onTrafficPoliceCall != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _calling
                        ? null
                        : () async {
                            await widget.onTrafficPoliceCall!();
                          },
                    icon: const Icon(Icons.local_police_outlined,
                        size: 17, color: kInkSoft),
                    label: const Text(
                      'شرطة المرور $kDriverTrafficPoliceNumber',
                      style: TextStyle(
                        color: kInkSoft,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              // The two calm answers as one short pair, not two more slabs.
              Row(
                children: [
                  Expanded(
                    child: _SafetyPill(
                      label: 'تعرضتُ لحادث، لكني بخير',
                      icon: Icons.health_and_safety_rounded,
                      color: kAmber,
                      onTap: () =>
                          widget.onAnswer(SafetyAnswer.accidentButFine),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SafetyPill(
                      label: 'لم يحدث شيء',
                      icon: Icons.check_circle_rounded,
                      color: kMint,
                      onTap: () =>
                          widget.onAnswer(SafetyAnswer.nothingHappened),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              // «في زحمة» stays quiet: it is a postponement, not an answer.
              SizedBox(
                height: 36,
                child: TextButton(
                  onPressed: widget.onTraffic,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.traffic_rounded, size: 15, color: kMuted),
                      SizedBox(width: 6),
                      Text(
                        'في زحمة',
                        style: TextStyle(
                          color: kMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
