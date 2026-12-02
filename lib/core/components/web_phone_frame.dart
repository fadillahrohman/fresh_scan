import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// In a desktop browser, shows the app at phone size, scaled down to fit
/// the window, so the phone layouts do not overflow. Does nothing on a
/// phone or in a narrow browser window.
///
/// Use as `MaterialApp.builder`.
Widget webPhoneFrame(BuildContext context, Widget? child) {
  final app = child ?? const SizedBox.shrink();
  final mq = MediaQuery.of(context);
  if (!kIsWeb || mq.size.width <= 500) return app;

  const phone = Size(400, 860);
  final scale = math.min(1.0, mq.size.height / phone.height);

  return ColoredBox(
    color: const Color(0xFF2B2F2A),
    child: Center(
      child: SizedBox(
        width: phone.width * scale,
        height: phone.height * scale,
        child: FittedBox(
          child: SizedBox.fromSize(
            size: phone,
            child: ClipRect(
              child: MediaQuery(
                data: mq.copyWith(
                  size: phone,
                  padding: EdgeInsets.zero,
                  viewPadding: EdgeInsets.zero,
                ),
                child: app,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
