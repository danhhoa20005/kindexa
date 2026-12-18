import '../../../../core/formatting/formatters.dart';
import '../../../../l10n/gen/app_localizations.dart';

/// Định dạng nhãn thời gian gửi & người ghi cho sổ chăm sóc, không bao giờ để thừa dấu `· ` khi thiếu tên người ghi.
String formatCareSentBanner(AppLocalizations l10n, {required DateTime? sentAt, required String recordedByName}) {
  final author = recordedByName.trim();
  if (sentAt != null && author.isNotEmpty) {
    return l10n.dailyCareSentInfo(Formatters.time(sentAt), author);
  }
  if (sentAt != null) {
    return l10n.dailyCareSentAt(Formatters.time(sentAt));
  }
  if (author.isNotEmpty) {
    return l10n.dailyCareRecordedBy(author);
  }
  return l10n.ptUpChatSentConfirmed;
}
