// N3XRA Support: the first-run "One-time help" / "Ongoing support" choice.
//
// Neither choice grants access by itself. One-time help allows only the
// one-time password; Ongoing support allows a permanent password too, but the
// client sets that password themselves. Strings are plain English on purpose
// (N3XRA's clients are English-speaking) so no keys are added to src/lang.
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';

const kN3xraSupportTypeOption = 'n3xra-support-type';
const kN3xraOneTime = 'one-time';
const kN3xraOngoing = 'ongoing';

String n3xraSupportType() =>
    bind.mainGetLocalOption(key: kN3xraSupportTypeOption);

String n3xraSupportTypeLabel() {
  switch (n3xraSupportType()) {
    case kN3xraOneTime:
      return 'One-time help';
    case kN3xraOngoing:
      return 'Ongoing support';
    default:
      return 'Not chosen yet';
  }
}

/// Asks once, the first time the app opens. Later changes go through Settings.
void n3xraShowSupportTypeOnFirstRun(BuildContext context) {
  if (n3xraSupportType().isNotEmpty) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted && n3xraSupportType().isEmpty) {
      n3xraShowSupportTypeDialog(context, firstRun: true);
    }
  });
}

Future<void> n3xraShowSupportTypeDialog(BuildContext context,
    {bool firstRun = false}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !firstRun,
    builder: (_) => _SupportTypeDialog(firstRun: firstRun),
  );
}

/// The body of the "Support type" card in Settings > General.
class N3xraSupportTypeSetting extends StatefulWidget {
  const N3xraSupportTypeSetting({Key? key}) : super(key: key);

  @override
  State<N3xraSupportTypeSetting> createState() =>
      _N3xraSupportTypeSettingState();
}

class _N3xraSupportTypeSettingState extends State<N3xraSupportTypeSetting> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 15),
      child: Row(
        children: [
          Expanded(child: Text('Current: ${n3xraSupportTypeLabel()}')),
          ElevatedButton(
            onPressed: () async {
              await n3xraShowSupportTypeDialog(context);
              if (mounted) setState(() {});
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }
}

enum _Step { choose, oneTime, ongoing }

class _SupportTypeDialog extends StatefulWidget {
  final bool firstRun;
  const _SupportTypeDialog({required this.firstRun});

  @override
  State<_SupportTypeDialog> createState() => _SupportTypeDialogState();
}

class _SupportTypeDialogState extends State<_SupportTypeDialog> {
  _Step _step = _Step.choose;
  bool _busy = false;

  Future<void> _choose(String type) async {
    setState(() => _busy = true);
    // One-time: only the one-time password works, so any permanent password
    // set earlier for ongoing support stops working. Ongoing: RustDesk's
    // default (either password); no permanent password is set here.
    await gFFI.serverModel.setVerificationMethod(
        type == kN3xraOneTime ? kUseTemporaryPassword : kUseBothPasswords);
    await bind.mainSetLocalOption(key: kN3xraSupportTypeOption, value: type);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _step = type == kN3xraOneTime ? _Step.oneTime : _Step.ongoing;
    });
  }

  @override
  Widget build(BuildContext context) {
    late final String title;
    late final Widget body;
    final actions = <Widget>[];
    switch (_step) {
      case _Step.choose:
        title = 'How can N3XRA help you?';
        body = _chooseBody();
        if (!widget.firstRun) {
          actions.add(TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel')));
        }
        break;
      case _Step.oneTime:
        title = 'One-time help';
        body = _oneTimeBody();
        actions.add(_doneButton());
        break;
      case _Step.ongoing:
        title = 'Ongoing support';
        body = _ongoingBody();
        actions.add(_doneButton());
        break;
    }
    return AlertDialog(
      title: Text(title),
      content: SizedBox(width: 460, child: SingleChildScrollView(child: body)),
      actions: actions,
    );
  }

  Widget _doneButton() => ElevatedButton(
      onPressed: () => Navigator.of(context).pop(), child: const Text('Done'));

  Widget _chooseBody() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _option(
          'One-time help',
          'Your N3XRA technician helps you this time only. You give them a '
              'one-time password and click Accept. Nothing stays set up.',
          kN3xraOneTime,
        ),
        const SizedBox(height: 12),
        _option(
          'Ongoing support',
          'N3XRA can help you again later, even when you are away, using a '
              'password you approve. You can turn it off at any time.',
          kN3xraOngoing,
        ),
        const SizedBox(height: 12),
        const Text('You can change this later in Settings.'),
      ],
    );
  }

  Widget _option(String title, String detail, String type) {
    return OutlinedButton(
      onPressed: _busy ? null : () => _choose(type),
      style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.all(14), alignment: Alignment.centerLeft),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(detail),
        ],
      ),
    );
  }

  Widget _idAndPassword({required bool withPassword}) {
    final model = gFFI.serverModel;
    return AnimatedBuilder(
      animation: Listenable.merge([model.serverId, model.serverPasswd]),
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _big('ID', model.serverId.text),
          if (withPassword) _big('One-time password', model.serverPasswd.text),
        ],
      ),
    );
  }

  Widget _big(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          SelectableText(value,
              style:
                  const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _oneTimeBody() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
            'Read these to your N3XRA technician, then click Accept when asked.'),
        const SizedBox(height: 8),
        _idAndPassword(withPassword: true),
        const SizedBox(height: 8),
        const Text('The one-time password changes after each session. '
            'Nothing stays set up on this computer.'),
      ],
    );
  }

  Widget _ongoingBody() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Your N3XRA technician sets this up together with you, '
            'on a call.'),
        const SizedBox(height: 8),
        const Text('- You choose a unique password and type it yourself, in '
            'Settings > Security > Set permanent password. Without it, nobody '
            'can connect unless you click Accept.'),
        const SizedBox(height: 4),
        const Text('- You can turn it off at any time: Settings > General > '
            'Support type > Change > One-time help. The password then stops '
            'working.'),
        const SizedBox(height: 8),
        const Text('Read this ID to your technician:'),
        _idAndPassword(withPassword: false),
      ],
    );
  }
}
