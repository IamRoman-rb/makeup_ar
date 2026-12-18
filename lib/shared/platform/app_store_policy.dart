import 'package:flutter/foundation.dart';

/// The iOS release does not offer StoreKit purchases yet, so it must not expose
/// web-purchased VIP benefits or the VIP-backed AI chat.
bool get isAppStoreIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
