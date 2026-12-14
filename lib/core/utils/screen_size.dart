import 'package:flutter/widgets.dart';

extension ScreenSize on BuildContext {
  bool get shortScreen => MediaQuery.sizeOf(this).height < 700;
  bool get tablet => MediaQuery.sizeOf(this).shortestSide >= 600;
}
