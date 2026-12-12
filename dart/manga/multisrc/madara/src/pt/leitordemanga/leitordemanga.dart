import '../../../../../../../model/source.dart';

Source get leitordemangaSource => _leitordemangaSource;
Source _leitordemangaSource = Source(
  name: "Leitor de Mangá",
  baseUrl: "https://leitordemanga.com",
  lang: "pt-br",
  isNsfw: false,
  typeSource: "madara",
  iconUrl:
      "https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/dart/manga/multisrc/madara/src/pt/leitordemanga/icon.png",
  dateFormat: "dd/MM/yyyy",
  dateFormatLocale: "pt-br",
);
