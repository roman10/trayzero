import 'package:material_ui/material_ui.dart';

/// A six-digit pairing code, large, read out digit by digit: it is the
/// only thing the person compares between the two devices.
class PairingCodeText extends StatelessWidget {
  const PairingCodeText(this.code, {super.key});
  final String code;

  @override
  Widget build(BuildContext context) => Semantics(
    label: code.split('').where((c) => c != ' ').join(' '),
    excludeSemantics: true,
    child: Text(
      code,
      style: Theme.of(context).textTheme.displaySmall?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      textAlign: TextAlign.center,
    ),
  );
}
