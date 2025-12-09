import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'native_encrypted_storage_method_channel.dart';

abstract class NativeEncryptedStoragePlatform extends PlatformInterface {
  /// Constructs a NativeEncryptedStoragePlatform.
  NativeEncryptedStoragePlatform() : super(token: _token);

  static final Object _token = Object();

  static NativeEncryptedStoragePlatform _instance = MethodChannelNativeEncryptedStorage();

  /// The default instance of [NativeEncryptedStoragePlatform] to use.
  ///
  /// Defaults to [MethodChannelNativeEncryptedStorage].
  static NativeEncryptedStoragePlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [NativeEncryptedStoragePlatform] when
  /// they register themselves.
  static set instance(NativeEncryptedStoragePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
