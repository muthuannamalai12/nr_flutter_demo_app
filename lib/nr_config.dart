// ═══════════════════════════════════════════════════════════════
//  lib/nr_config.dart
//  ▸ PASTE YOUR NEW RELIC APPLICATION TOKENS HERE
// ═══════════════════════════════════════════════════════════════
//
//  How to find your tokens:
//  1. Log in to https://one.newrelic.com
//  2. Go to  Add Data  →  Mobile  →  Flutter
//  3. Select (or create) your app
//  4. Copy the token shown on the instrumentation page
//  5. Paste below — Android and iOS tokens are different values
//
// ═══════════════════════════════════════════════════════════════

class NrConfig {
  // ──────────────────────────────────────────────────────────
  // 🔑  ANDROID TOKEN
  // Replace the placeholder string with your real token.
  // ──────────────────────────────────────────────────────────
  static const String androidAppToken =
      'AA83bc7ec6035df98f013ccbd4bd494ba526fd3764-NRMA'; // ← ANDROID


  // ──────────────────────────────────────────────────────────
  // 🔑  IOS TOKEN
  // Replace the placeholder string with your real token.
  // ──────────────────────────────────────────────────────────
  static const String iosAppToken =
      'PASTE_YOUR_IOS_NEW_RELIC_TOKEN_HERE'; // ← IOS
}
