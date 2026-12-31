import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/release_policy.dart';

/// Covers the whole app with the force-update sheet when the server says this
/// version is too old.
///
/// It is a widget over the app, not a dialog: nothing can close it. There is no
/// X, no cancel and no barrier to tap, and the back button is swallowed, so the
/// only way out is the update button.
class ForceUpdateGate extends StatefulWidget {
  const ForceUpdateGate({
    super.key,
    required this.app,
    required this.child,
    this.loader,
    this.currentVersion,
  });

  /// 'customer', 'merchant' or 'delivery': the row the server is read for.
  final String app;
  final Widget child;

  /// Test seams. In the app both are left null: the policy comes from the
  /// server and the version from the platform package info.
  final Future<ReleasePolicy?> Function(String app)? loader;
  final Future<String>? currentVersion;

  @override
  State<ForceUpdateGate> createState() => _ForceUpdateGateState();
}

class _ForceUpdateGateState extends State<ForceUpdateGate> {
  ReleasePolicy? _policy;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    String version;
    try {
      version = await (widget.currentVersion ??
          PackageInfo.fromPlatform().then((info) => info.version));
    } catch (_) {
      // No platform package info (a preview, a test): nothing to compare.
      return;
    }
    ReleasePolicy? policy;
    try {
      policy = await (widget.loader ?? ReleasePolicy.load)(widget.app);
    } catch (_) {
      policy = null;
    }
    if (!mounted) return;
    setState(() {
      _version = version;
      _policy = policy;
    });
  }

  bool get _blocked {
    final policy = _policy;
    if (policy == null || _version.isEmpty) return false;
    return policy.blocks(_version);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_blocked)
          Positioned.fill(
            child: PopScope(
              canPop: false,
              child: _UpdateBlocker(
                policy: _policy!,
                version: _version,
              ),
            ),
          ),
      ],
    );
  }
}

class _UpdateBlocker extends StatelessWidget {
  const _UpdateBlocker({required this.policy, required this.version});

  final ReleasePolicy policy;
  final String version;

  Future<void> _open() async {
    final uri = Uri.tryParse(policy.updateUrl);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      /* Nothing else to offer: the sheet stays and the button can be tapped
         again once there is a connection. */
    }
  }

  @override
  Widget build(BuildContext context) {
    // A tap anywhere outside the sheet is swallowed rather than closing it.
    // The Material is what gives the sheet the app's own font: this overlay
    // sits above the navigator, so nothing else would.
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: () {},
        child: ColoredBox(
          color: const Color(0xB310203F),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3E9F4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Image.asset(
                      'assets/demo/mascot.png',
                      height: 124,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr('update.title'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr('update.body'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.7,
                        color: kMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _pill(
                            label: tr('update.yours'),
                            value: version,
                            strong: false,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _pill(
                            label: tr('update.required'),
                            value: policy.minVersion,
                            strong: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _open,
                        icon: const Icon(Icons.system_update_alt_rounded,
                            size: 20),
                        label: Text(
                          tr('update.button'),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: kBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill({
    required String label,
    required String value,
    required bool strong,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: strong ? const Color(0xFFEAF1FF) : const Color(0xFFF4F7FD),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: kMuted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: strong ? kBlue : kInk,
            ),
          ),
        ],
      ),
    );
  }
}
