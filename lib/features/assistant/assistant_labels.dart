import '../../domain/assistant/assistant_client.dart';
import '../../l10n/gen/app_localizations.dart';

extension AssistantAccessLabels on AssistantAccess {
  String label(AppLocalizations l10n) => switch (this) {
    AssistantAccess.read => l10n.assistantsAccessRead,
    AssistantAccess.capture => l10n.assistantsAccessCapture,
    AssistantAccess.change => l10n.assistantsAccessChange,
  };

  String description(AppLocalizations l10n) => switch (this) {
    AssistantAccess.read => l10n.assistantsAccessReadBody,
    AssistantAccess.capture => l10n.assistantsAccessCaptureBody,
    AssistantAccess.change => l10n.assistantsAccessChangeBody,
  };
}
