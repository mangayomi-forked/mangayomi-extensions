import '../../../../../../../model/source.dart';

Source get miauscanSource => _miauscanSource;
Source _miauscanSource = Source(
  name: "Miau Scan",
  baseUrl: "https://leer.lectovela.com",
  lang: "all",
  isNsfw: false,
  typeSource: "mangareader",
  iconUrl:
      "https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/$branchName/dart/manga/multisrc/mangareader/src/all/miauscan/icon.png",
  dateFormat: "dd/MM/yyyy",
  dateFormatLocale: "es",
);
