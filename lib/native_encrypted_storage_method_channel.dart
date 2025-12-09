import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'native_encrypted_storage_platform_interface.dart';

/// An implementation of [NativeEncryptedStoragePlatform] that uses method channels.
class MethodChannelNativeEncryptedStorage extends NativeEncryptedStoragePlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('native_encrypted_storage');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
