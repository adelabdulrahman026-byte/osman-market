import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/support_service.dart';
import '../state/app_scope.dart';
import '../widgets/motion_extra.dart';
import '../widgets/ui.dart';

/// The reasons a complaint can carry, in the customer's language. The list is
/// built on demand rather than kept as a constant, because it is read text.
List<String> complaintReasons() => [
      tr('support.reasonLate'),
      tr('support.reasonMissing'),
      tr('support.reasonQuality'),
      tr('support.reasonDriver'),
      tr('support.reasonPayment'),
      tr('support.reasonOther'),
    ];

/// Opens the complaint form. Pass [orderCode] when the complaint is about one
/// delivered order so the store sees which order it belongs to.
Future<void> showComplaintSheet(
  BuildContext context, {
  String orderCode = '',
}) async {
  final state = AppScope.of(context, listen: false);
  final note = TextEditingController();
  var reason = complaintReasons().first;
  var sending = false;
  var done = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          20 + MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: done
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: Color(0xFF12A150), size: 46),
                  SizedBox(height: 12),
                  Text(
                    tr('support.received'),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    orderCode.isEmpty
                        ? tr('support.willReview')
                        : tr('support.orderLogged', vars: {'code': orderCode}),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 12, color: kMuted, height: 1.7),
                  ),
                  SizedBox(height: 16),
                  PrimaryButton(
                    label: tr('support.ok'),
                    onTap: () => Navigator.pop(sheetContext),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orderCode.isEmpty
                        ? tr('support.newComplaint')
                        : tr('support.complaintOn', vars: {'code': orderCode}),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    tr('support.pickReason'),
                    style:
                        TextStyle(fontSize: 11.5, color: kMuted, height: 1.6),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: complaintReasons()
                        .map(
                          (r) => ChoiceChip(
                            label: Text(
                              r,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: reason == r ? Colors.white : kInk,
                              ),
                            ),
                            selected: reason == r,
                            selectedColor: kBlue,
                            backgroundColor: const Color(0xFFF2F5FB),
                            onSelected: (_) => setSheet(() => reason = r),
                          ),
                        )
                        .toList(),
                  ),
                  SizedBox(height: 14),
                  TextField(
                    controller: note,
                    minLines: 3,
                    maxLines: 5,
                    style: const TextStyle(fontSize: 13, color: kInk),
                    decoration: InputDecoration(
                      hintText: tr('support.detailsHint'),
                    ),
                  ),
                  SizedBox(height: 14),
                  PrimaryButton(
                    label: tr('support.sendComplaint'),
                    icon: Icons.send_rounded,
                    loading: sending,
                    onTap: () async {
                      setSheet(() => sending = true);
                      await SupportService.instance.fileComplaint(
                        reason: reason,
                        note: note.text,
                        orderCode: orderCode,
                        phone: state.profile?.phone ?? '',
                      );
                      if (!sheetContext.mounted) return;
                      setSheet(() {
                        sending = false;
                        done = true;
                      });
                    },
                  ),
                ],
              ),
      ),
    ),
  );
  note.dispose();
}

/// In-app support: a message thread with the store plus the customer's
/// complaints, so nothing goes through WhatsApp.
class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _input = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    SupportService.instance.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    final phone = AppScope.of(context, listen: false).profile?.phone ?? '';
    final sent = await SupportService.instance.sendMessage(text, phone: phone);
    if (!mounted) return;
    _input.clear();
    setState(() => _sending = false);
    if (!sent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('support.savedOffline')),
        ),
      );
      return;
    }
    ThanksToast.show(context, tr('support.messageReceived'));
  }

  @override
  Widget build(BuildContext context) {
    final service = SupportService.instance;
    final messages = service.messages;
    final tickets = service.tickets;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          tr('support.title'),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: kInk,
          ),
        ),
        iconTheme: const IconThemeData(color: kInk),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (tickets.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: kShadowSoft,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('support.myComplaints'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...tickets.take(3).map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                const Icon(Icons.report_problem_outlined,
                                    size: 15, color: kRose),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    t.orderCode.isEmpty
                                        ? t.reason
                                        : '${t.reason} • ${t.orderCode}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: kInk,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  t.sent
                                      ? tr('support.registered')
                                      : tr('support.willBeSent'),
                                  style: const TextStyle(
                                      fontSize: 10, color: kMuted),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            Expanded(
              child: messages.isEmpty
                  ? EmptyState(
                      emoji: '🎧',
                      title: tr('support.talkHere'),
                      body: tr('support.talkHereBody'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final m = messages[index];
                        return Align(
                          alignment: m.fromCustomer
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            constraints: const BoxConstraints(maxWidth: 280),
                            decoration: BoxDecoration(
                              color: m.fromCustomer
                                  ? Colors.white
                                  : kBlue.withValues(alpha: .08),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: m.fromCustomer ? kShadowSoft : null,
                            ),
                            child: Text(
                              m.text,
                              style: const TextStyle(
                                  fontSize: 12.5, color: kInk, height: 1.6),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 18,
                      offset: Offset(0, -4)),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          minLines: 1,
                          maxLines: 3,
                          style: const TextStyle(fontSize: 13, color: kInk),
                          decoration: InputDecoration(
                            hintText: tr('support.messageHint'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleIconButton(
                        icon: Icons.send_rounded,
                        background: kBlue,
                        foreground: Colors.white,
                        onTap: _sending ? () {} : _send,
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SoftButton(
                      label: tr('support.haveComplaint'),
                      icon: Icons.report_problem_outlined,
                      onTap: () => showComplaintSheet(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
