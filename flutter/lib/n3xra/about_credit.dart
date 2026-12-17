// N3XRA Support: credit and licence notice in Settings > About.
// RustDesk's own copyright and licence text stay below this, unchanged.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

class N3xraAboutCredit extends StatelessWidget {
  const N3xraAboutCredit({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const linkStyle = TextStyle(decoration: TextDecoration.underline);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SelectableText(
              'N3XRA Support is N3XRA\'s build of RustDesk, free and '
              'open-source software by Purslane Tech Pte. Ltd., licensed '
              'under the GNU Affero General Public License v3.0 (AGPL-3.0). '
              'N3XRA is not affiliated with RustDesk.'),
          const SizedBox(height: 4),
          InkWell(
            onTap: () =>
                launchUrlString('https://github.com/rustdesk/rustdesk'),
            child: const Text('RustDesk source code', style: linkStyle),
          ),
          InkWell(
            onTap: () => launchUrlString(
                'https://www.gnu.org/licenses/agpl-3.0.html'),
            child: const Text('GNU AGPL-3.0 licence', style: linkStyle),
          ),
        ],
      ),
    );
  }
}
