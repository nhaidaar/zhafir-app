import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

void registerFontLicense() {
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['DM Sans'], license);
  });
}
