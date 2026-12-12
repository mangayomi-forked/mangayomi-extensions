import '../../../../../../../model/source.dart';

Source get sweettimescanSource => _sweettimescanSource;

Source _sweettimescanSource = Source(
  name: "Sweet Time Scan",
  baseUrl: "https://sweetscan.net",
  lang: "pt-BR",

  typeSource: "madara",
  iconUrl:
      "https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/$branchName/dart/manga/multisrc/madara/src/pt/sweettimescan/icon.png",
  dateFormat: "MMMMM dd, yyyy",
  dateFormatLocale: "pt-br",
);
