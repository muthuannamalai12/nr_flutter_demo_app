import 'dart:io';
import 'package:flutter/material.dart';
import 'package:newrelic_mobile/config.dart';
import 'package:newrelic_mobile/loglevel.dart';
import 'package:newrelic_mobile/newrelic_mobile.dart';
import 'package:newrelic_mobile/newrelic_navigation_observer.dart';

import 'nr_config.dart';
import 'logger_service.dart';
import 'home_page.dart';

void main() {
  final String appToken = Platform.isAndroid
      ? NrConfig.androidAppToken
      : NrConfig.iosAppToken;

  Config config = Config(
    accessToken: appToken,
    analyticsEventEnabled: true,
    networkErrorRequestEnabled: true,
    networkRequestEnabled: true,
    crashReportingEnabled: true,
    interactionTracingEnabled: true,
    httpResponseBodyCaptureEnabled: true,
    loggingEnabled: true,
    httpInstrumentationEnabled: true,
    distributedTracingEnabled: true,
    offlineStorageEnabled: true,
    printStatementAsEventsEnabled: true,
    webViewInstrumentation: true,
    backgroundReportingEnabled: false,
    newEventSystemEnabled: false,
    fedRampEnabled: false,
    logLevel: LogLevel.DEBUG,
  );

  NewrelicMobile.instance.start(config, () {
    AppLogger.info(
        'NewRelic | Agent started on ${Platform.isAndroid ? "Android" : "iOS"}');
    runApp(const NewRelicDemoApp());
  });
}

class NewRelicDemoApp extends StatelessWidget {
  const NewRelicDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NR Flutter Demo',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [
        NewRelicNavigationObserver(),
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00A88F)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
