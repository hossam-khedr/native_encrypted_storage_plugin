import 'package:flutter/services.dart';
import 'package:native_encrypted_storage/src/native_encrypted_storage_exception.dart';

class NativeEncryptedStorage {
  static const MethodChannel _channel =
      MethodChannel('native_encrypted_storage/native');

  Future<void> write({required String key, required String value}) async {
    try {
      await _channel.invokeMethod('write', {'key': key, 'value': value});
    } on PlatformException catch (e) {
      throw NativeEncryptedStorageException(
        'Failed to write data: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw NativeEncryptedStorageException('Unexpected error: $e');
    }
  }

  Future<String?> read({required String key}) async {
    try {
      final result = await _channel.invokeMethod('read', {'key': key});
      return result;
    } on PlatformException catch (e) {
      throw NativeEncryptedStorageException(
        'Failed to read data: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw NativeEncryptedStorageException('Unexpected error: $e');
    }
  }

  Future<void> delete({required String key}) async {
    try {
      await _channel.invokeMethod('delete', {'key': key});
    } on PlatformException catch (e) {
      throw NativeEncryptedStorageException(
        'Failed to delete data: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw NativeEncryptedStorageException('Unexpected error: $e');
    }
  }

  Future<void> deleteAll() async {
    try {
      await _channel.invokeMethod('deleteAll');
    } on PlatformException catch (e) {
      throw NativeEncryptedStorageException(
        'Failed to delete all data: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw NativeEncryptedStorageException('Unexpected error: $e');
    }
  }

  Future<bool> containsKey({required String key}) async {
    try {
      final result = await _channel.invokeMethod<bool>('containsKey', {
        'key': key,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      throw NativeEncryptedStorageException(
        'Failed to check key: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw NativeEncryptedStorageException('Unexpected error: $e');
    }
  }

  Future<List<String>> getAllKeys() async {
    try {
      final result = await _channel.invokeMethod<List>('getAllKeys');
      return result?.cast<String>() ?? [];
    } on PlatformException catch (e) {
      throw NativeEncryptedStorageException(
        'Failed to get keys: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw NativeEncryptedStorageException('Unexpected error: $e');
    }
  }

  /// Get the raw encrypted value (Base64) for a key
  /// This shows what is actually stored in SharedPreferences
  Future<String?> getEncryptedValue({required String key}) async {
    try {
      final result = await _channel.invokeMethod<String>('getEncryptedValue', {
        'key': key,
      });
      return result;
    } on PlatformException catch (e) {
      throw NativeEncryptedStorageException(
        'Failed to get encrypted value: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw NativeEncryptedStorageException('Unexpected error: $e');
    }
  }
}
