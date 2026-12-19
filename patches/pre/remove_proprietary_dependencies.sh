#!/usr/bin/env bash

echo -n "Removing onyxsdk_pen dependency from pubspec.yaml: "
if grep -q "onyxsdk_pen" pubspec.yaml; then
  echo "found"
  sed -i -e '/onyxsdk_pen/d' pubspec.yaml
else
  echo "already done"
fi

echo -n "Removing onyxsdk_pen usage from lib/main.dart: "
if grep -q "onyxsdk_pen" lib/main.dart; then
  echo "found"
  sed -i -e '/onyxsdk_pen/d' lib/main.dart
  sed -i -e '/OnyxSdkPenArea.init()/d' lib/main.dart
else
  echo "already done"
fi

echo -n "Removing onyxsdk_pen usage from lib/components/canvas/canvas.dart: "
if grep -q "onyxsdk_pen" lib/components/canvas/canvas.dart; then
  echo "found"
  sed -i -e '/onyxsdk_pen/d' lib/components/canvas/canvas.dart
  # Replace `OnyxSdkPenArea(\n...child:` with `SizedBox(\n...child:`
  sed -i '
    /child: OnyxSdkPenArea(/,/child: InnerCanvas(/ {
      /child: OnyxSdkPenArea(/c\                  child: SizedBox(
      /child: InnerCanvas(/!d
    }
  ' lib/components/canvas/canvas.dart
  # Remove _getOnyxTool() function
  sed -i '/OnyxStrokeStyle _getOnyxTool(Tool currentTool) {/,/^  }/d' lib/components/canvas/canvas.dart
else
  echo "already done"
fi

# remove Onyx maven repo
echo -n "Removing Onyx,jitpack maven repo: "
# check if android/build.gradle.kts contains "repo.boox.com"
if grep -q "repo.boox.com" "android/build.gradle.kts"; then
  echo "found"
  sed -i -e '5,8d' android/build.gradle.kts
else
  echo "already done"
fi

# remove sentry dependencies (Sentry is open source but removed anyway)
echo -n "Removing sentry dependencies: "
if grep -q "sentry_flutter" pubspec.yaml; then
  echo -n "sentry_flutter, "
  sed -i -e '/sentry_flutter/d' pubspec.yaml
fi
if grep -q "sentry_logging" pubspec.yaml; then
  echo -n "sentry_logging, "
  sed -i -e '/sentry_logging/d' pubspec.yaml
fi
if grep -q "sentry_dart_plugin" pubspec.yaml; then
  echo -n "sentry_dart_plugin, "
  sed -i -e '/sentry_dart_plugin/d' pubspec.yaml
fi
echo "done"

# remove sentry code
echo -n "Removing sentry code: "
if [ -f "lib/data/sentry/_sentry_init_foss.dart" ]; then
  echo "found"
  mv lib/data/sentry/_sentry_init_foss.dart lib/data/sentry/sentry_init.dart
  rm -f lib/data/sentry/sentry_filter.dart
  rm -f test/sentry_filter_test.dart
else
  echo "not found"
fi

# remove firebase analytics dependencies and usage
echo -n "Removing firebase dependencies: "
if grep -q "firebase_core" pubspec.yaml; then
  echo -n "firebase_core, "
  sed -i -e '/firebase_core/d' pubspec.yaml
fi
if grep -q "firebase_analytics" pubspec.yaml; then
  echo -n "firebase_analytics, "
  sed -i -e '/firebase_analytics/d' pubspec.yaml
fi
echo "done"

echo -n "Removing firebase usage from lib/main.dart: "
if grep -q "firebase_analytics" lib/main.dart; then
  echo "found"
  sed -i -e '/firebase_analytics/d' -e '/firebase_core/d' -e '/package:saber\/data\/version.dart/d' lib/main.dart
  sed -i '/^Future<void> _initFirebaseAnalytics() async {/,/^}/d' lib/main.dart
  sed -i -e '/await _initFirebaseAnalytics();/d' lib/main.dart
else
  echo "already done"
fi

echo -n "Removing firebase usage from lib/data/monetization/conversion_analytics.dart: "
if grep -q "firebase_analytics" lib/data/monetization/conversion_analytics.dart; then
  echo "found"
  sed -i -e '/firebase_analytics/d' -e '/firebase_core/d' lib/data/monetization/conversion_analytics.dart
  sed -i '/^  static void _defaultFirebaseDispatcher(/,/^  }/c\  static void _defaultFirebaseDispatcher(String name, Map<String, Object> parameters) {}' lib/data/monetization/conversion_analytics.dart
else
  echo "already done"
fi
