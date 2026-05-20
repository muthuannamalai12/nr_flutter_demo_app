// lib/home_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:newrelic_mobile/newrelic_mobile.dart';

import 'logger_service.dart';
import 'user_id_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _userIdController = TextEditingController();
  final _eventNameController = TextEditingController(text: 'MyTestEvent');
  final _attrKeyController = TextEditingController(text: 'testKey');
  final _attrValueController = TextEditingController(text: 'testValue');

  String _statusLog = 'Tap an action to begin.\n';
  bool _loading = false;
  String? _currentUserId;

  final String _platform = Platform.isAndroid ? '🤖 Android' : '🍎 iOS';

  void _appendLog(String line, {bool isError = false}) {
    final prefix = isError ? '❌' : '✅';
    setState(() {
      _statusLog =
          '$prefix  ${DateTime.now().toLocal().toString().substring(11, 19)}  $line\n$_statusLog';
    });
  }

  void _setLoading(bool v) => setState(() => _loading = v);

  Future<void> _handleSetUserId() async {
    _setLoading(true);
    final id = _userIdController.text.trim();
    AppLogger.info('UI | Set User ID button tapped — input="$id"');
    final result = await UserIdService.setUserId(id);
    _appendLog(result.message, isError: !result.success);
    if (result.success) setState(() => _currentUserId = id);
    _setLoading(false);
  }

  Future<void> _handleClearUserId() async {
    _setLoading(true);
    await UserIdService.clearUserId();
    setState(() => _currentUserId = null);
    _appendLog('User ID cleared');
    _setLoading(false);
  }

  Future<void> _handleRecordCustomEvent() async {
    _setLoading(true);
    final name = _eventNameController.text.trim();
    AppLogger.info('UI | Recording custom event "$name"');
    try {
      NewrelicMobile.instance.recordCustomEvent(
        name,
        eventName: name,
        eventAttributes: {
          'triggeredBy': 'manualTest',
          'platform': _platform,
          'userId': _currentUserId ?? 'not_set',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      AppLogger.info('Custom event "$name" recorded');
      _appendLog('Custom event "$name" recorded');
    } catch (e) {
      AppLogger.error('Custom event failed', error: e);
      _appendLog('Custom event failed: $e', isError: true);
    }
    _setLoading(false);
  }

  Future<void> _handleRecordBreadcrumb() async {
    _setLoading(true);
    const name = 'TestBreadcrumb';
    AppLogger.info('UI | Recording breadcrumb "$name"');
    try {
      NewrelicMobile.instance.recordBreadcrumb(
        name,
        eventAttributes: {
          'screen': 'HomePage',
          'platform': _platform,
          'userId': _currentUserId ?? 'not_set',
        },
      );
      AppLogger.info('Breadcrumb "$name" recorded');
      _appendLog('Breadcrumb "$name" recorded');
    } catch (e) {
      AppLogger.error('Breadcrumb failed', error: e);
      _appendLog('Breadcrumb failed: $e', isError: true);
    }
    _setLoading(false);
  }

  Future<void> _handleSetAttribute() async {
    _setLoading(true);
    final key = _attrKeyController.text.trim();
    final value = _attrValueController.text.trim();
    AppLogger.info('UI | Setting attribute $key=$value');
    try {
      NewrelicMobile.instance.setAttribute(key, value);
      AppLogger.info('Attribute set: $key=$value');
      _appendLog('Attribute set: $key = "$value"');
    } catch (e) {
      AppLogger.error('setAttribute failed', error: e);
      _appendLog('setAttribute failed: $e', isError: true);
    }
    _setLoading(false);
  }

  Future<void> _handleRecordError() async {
    _setLoading(true);
    AppLogger.info('UI | Sending test non-fatal error to New Relic');
    try {
      NewrelicMobile.instance.recordError(
        Exception('Test non-fatal exception from Flutter'),
        StackTrace.current,
        attributes: {
          'reason': 'manual_test',
          'platform': _platform,
          'userId': _currentUserId ?? 'not_set',
        },
        isFatal: false,
      );
      AppLogger.info('Non-fatal error recorded');
      _appendLog('Non-fatal error sent to New Relic');
    } catch (e) {
      AppLogger.error('recordError failed', error: e);
      _appendLog('recordError failed: $e', isError: true);
    }
    _setLoading(false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00A88F),
        title: Text(
          'New Relic Flutter Demo  $_platform',
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Badge(
                  label: 'Current User ID',
                  value: _currentUserId ?? '(not set)',
                  color: _currentUserId != null
                      ? const Color(0xFF00A88F)
                      : Colors.grey,
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: '🔑  Set Custom User ID',
                  subtitle:
                      'Identifies this session in New Relic.\nNRQL: SELECT * FROM MobileSession WHERE userId = \'<id>\'',
                  children: [
                    _StyledTextField(
                      controller: _userIdController,
                      label: 'User ID  (e.g. user_12345)',
                      hint: 'Enter user ID to test',
                    ),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: _ActionButton(
                          label: 'Set User ID',
                          color: const Color(0xFF00A88F),
                          onTap: _handleSetUserId,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionButton(
                          label: 'Clear User ID',
                          color: Colors.redAccent,
                          onTap: _handleClearUserId,
                        ),
                      ),
                    ]),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: '📡  Record Custom Event',
                  subtitle:
                      'NRQL: SELECT * FROM <EventName> SINCE 30 minutes ago',
                  children: [
                    _StyledTextField(
                        controller: _eventNameController,
                        label: 'Event Name'),
                    const SizedBox(height: 10),
                    _ActionButton(
                      label: 'Record Custom Event',
                      color: const Color(0xFF4F8EF7),
                      onTap: _handleRecordCustomEvent,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: '🏷  Set Session Attribute',
                  subtitle:
                      'Attaches key-value pairs to every event in this session.',
                  children: [
                    Row(children: [
                      Expanded(
                          child: _StyledTextField(
                              controller: _attrKeyController, label: 'Key')),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _StyledTextField(
                              controller: _attrValueController,
                              label: 'Value')),
                    ]),
                    const SizedBox(height: 10),
                    _ActionButton(
                      label: 'Set Attribute',
                      color: const Color(0xFFB06AF4),
                      onTap: _handleSetAttribute,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: _ActionButton(
                      label: '🍞  Breadcrumb',
                      color: const Color(0xFFF4A84A),
                      onTap: _handleRecordBreadcrumb,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ActionButton(
                      label: '💥  Non-Fatal Error',
                      color: Colors.redAccent,
                      onTap: _handleRecordError,
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF30363D)),
                  ),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(minHeight: 180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📋  Action Log',
                          style: TextStyle(
                              color: Color(0xFF8B949E),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2)),
                      const Divider(color: Color(0xFF30363D)),
                      Text(
                        _statusLog,
                        style: const TextStyle(
                            color: Color(0xFFE6EDF3),
                            fontFamily: 'monospace',
                            fontSize: 12,
                            height: 1.7),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          if (_loading)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFF00A88F)),
            ),
        ],
      ),
    );
  }
}

// ── Reusable widgets ──────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Badge({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(100)),
      ),
      child: Row(children: [
        Text('$label: ',
            style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        Expanded(
            child: Text(value,
                style: const TextStyle(color: Colors.white70),
                overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title, subtitle;
  final List<Widget> children;
  const _SectionCard(
      {required this.title, required this.subtitle, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14)),
        const SizedBox(height: 4),
        Text(subtitle,
            style: const TextStyle(
                color: Color(0xFF8B949E), fontSize: 11, height: 1.5)),
        const SizedBox(height: 12),
        ...children,
      ]),
    );
  }
}

class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  const _StyledTextField(
      {required this.controller, required this.label, this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Color(0xFF8B949E)),
        hintStyle: const TextStyle(color: Color(0xFF30363D)),
        filled: true,
        fillColor: const Color(0xFF0D1117),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFF30363D)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFF30363D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFF00A88F)),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }
}
