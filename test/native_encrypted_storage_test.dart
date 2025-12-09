
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_encrypted_storage/native_encrypted_storage.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel channel = MethodChannel('native_encrypted_storage/native');
  final storage  = NativeEncryptedStorage();

  setUp((){
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall)async{
          switch(methodCall.method){
            case 'write':
              return true;
            case 'read':
              final key = methodCall.arguments['key'];
              if (key == 'test_key') {
                return 'test_value';
              }
              return null;
            case 'delete':
              return true;
            case 'deleteAll':
              return true;
            case 'containsKey':
              final key = methodCall.arguments['key'];
              return key == 'test_key';
            case 'getAllKeys':
              return ['test_key', 'another_key'];
            default:
              return null;
          }
    });
  });
  tearDown((){
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('NativeEncryptedStorage Tests', () {
    test('write should complete without error', () async {
      expect(
            () async => await storage.write(key: 'test_key', value: 'test_value'),
        returnsNormally,
      );
    });

    test('read should return correct value', () async {
      final result = await storage.read(key: 'test_key');
      expect(result, 'test_value');
    });

    test('read should return null for non-existent key', () async {
      final result = await storage.read(key: 'non_existent');
      expect(result, null);
    });

    test('delete should complete without error', () async {
      expect(
            () async => await storage.delete(key: 'test_key'),
        returnsNormally,
      );
    });

    test('deleteAll should complete without error', () async {
      expect(
            () async => await storage.deleteAll(),
        returnsNormally,
      );
    });

    test('containsKey should return true for existing key', () async {
      final result = await storage.containsKey(key: 'test_key');
      expect(result, true);
    });

    test('containsKey should return false for non-existent key', () async {
      final result = await storage.containsKey(key: 'non_existent');
      expect(result, false);
    });

    test('getAllKeys should return list of keys', () async {
      final result = await storage.getAllKeys();
      expect(result, isA<List<String>>());
      expect(result.length, 2);
      expect(result, contains('test_key'));
      expect(result, contains('another_key'));
    });
  });
}

