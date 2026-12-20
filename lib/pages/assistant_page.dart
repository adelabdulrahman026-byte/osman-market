import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/assistant_service.dart';
import '../state/app_scope.dart';
import '../widgets/motion_extra.dart';
import '../widgets/ui.dart';
import 'cart_page.dart';
import 'offers_page.dart';
import 'orders_page.dart';
import 'support_page.dart';

class _Bubble {
  _Bubble(this.text, {required this.mine, this.action});

  final String text;
  final bool mine;
  final String? action;
}

/// عثمان: the in-app assistant. Answers from the customer's own orders, cart,
/// zone and the catalogue, so nothing leaves the app to answer a question.
class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_Bubble> _messages = [];
  bool _thinking = false;

  @override
  void initState() {
    super.initState();
    _messages.add(_Bubble(
      'أهلاً بيك. أنا عثمان، مساعدك في عثمان ماركت. '
      'اسألني عن طلبك، التوصيل، العروض، أو أي منتج بتدور عليه.',
      mine: false,
    ));
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final question = (preset ?? _input.text).trim();
    if (question.isEmpty) return;
    final state = AppScope.of(context, listen: false);
    setState(() {
      _messages.add(_Bubble(question, mine: true));
      _input.clear();
      _thinking = true;
    });
    _scrollToEnd();
    // A short beat so the answer does not land before the question reads,
    // with the typing dots showing while it works. Input stays open.
    await Future<void>.delayed(const Duration(milliseconds: 620));
    if (!mounted) return;
    final reply = await AssistantService.instance.answer(question, state);
    setState(() {
      _thinking = false;
      _messages.add(_Bubble(reply.text, mine: false, action: reply.action));
    });
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _open(String action) {
    final Widget? page = switch (action) {
      'orders' => const OrdersPage(),
      'cart' => const CartPage(),
      'offers' => const OffersPage(),
      'support' => const SupportPage(),
      _ => null,
    };
    if (page == null) return;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  String _actionLabel(String action) => switch (action) {
        'orders' => 'افتح طلباتي',
        'cart' => 'افتح السلة',
        'offers' => 'شوف العروض',
        'support' => 'الدعم والشكاوى',
        _ => 'افتح',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: kInk),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6C9BFF), Color(0xFF2E6BFF)],
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                'ع',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'عثمان',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                Text(
                  'مساعدك في الماركت',
                  style: TextStyle(fontSize: 10, color: kMuted),
                ),
              ],
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                itemCount: _messages.length + (_thinking ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    // The assistant is thinking: a bubble with three pulsing
                    // dots, in the same place the answer will land.
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: kShadowSoft,
                          ),
                          child: const TypingDots(),
                        ),
                      ),
                    );
                  }
                  final bubble = _messages[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: bubble.mine
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 11),
                          constraints: const BoxConstraints(maxWidth: 300),
                          decoration: BoxDecoration(
                            color: bubble.mine
                                ? const Color(0xFF2E6BFF)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: bubble.mine ? null : kShadowSoft,
                          ),
                          child: Text(
                            bubble.text,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.7,
                              color: bubble.mine ? Colors.white : kInk,
                            ),
                          ),
                        ),
                        if (bubble.action != null) ...[
                          const SizedBox(height: 6),
                          SoftButton(
                            label: _actionLabel(bubble.action!),
                            icon: Icons.arrow_back_rounded,
                            height: 36,
                            onTap: () => _open(bubble.action!),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            if (_messages.length <= 1)
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: AssistantService.suggestions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final suggestion = AssistantService.suggestions[index];
                    return PressableScale(
                      onTap: () => _send(suggestion),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: const Color(0xFFE3ECFA)),
                        ),
                        child: Text(
                          suggestion,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: kInk,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 18,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      style: const TextStyle(fontSize: 13, color: kInk),
                      decoration: const InputDecoration(
                        hintText: 'اسأل عثمان…',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleIconButton(
                    icon: Icons.send_rounded,
                    background: kBlue,
                    foreground: Colors.white,
                    onTap: _send,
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
