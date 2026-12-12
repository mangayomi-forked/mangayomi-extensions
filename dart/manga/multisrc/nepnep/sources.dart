import '../../../../model/source.dart';

import 'src/en/mangasee/mangasee.dart';

const nepnepVersion = "0.0.7";
const nepnepSourceCodeUrl =
    "https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/$branchName/dart/manga/multisrc/nepnep/nepnep.dart";

List<Source> get nepnepSourcesList => _nepnepSourcesList;
List<Source> _nepnepSourcesList =
    [
          //MangaSee (EN)
          mangaseeSource,
        ]
        .map(
          (e) => e
            ..itemType = ItemType.manga
            ..sourceCodeUrl = nepnepSourceCodeUrl
            ..version = nepnepVersion,
        )
        .toList();
