import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:native_encrypted_storage/native_encrypted_storage.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Native Encrypted Storage Demo',
      theme: ThemeData(primarySwatch: Colors.red),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  NativeEncryptedStorage storage = NativeEncryptedStorage();
  final _keyController = TextEditingController(text: 'your_key');
  final _valueController = TextEditingController(text: '1234Token');
  String _outPut = '';
  String _encryptionPrivew = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Encryption Test'), centerTitle: true),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              TextField(
                controller: _keyController,
                decoration: InputDecoration(
                  labelText: 'Key',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _valueController,
                decoration: InputDecoration(
                  labelText: 'Value',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _getData,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: Text(
                  'Get Value',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: Text(
                  'Save Value',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _showEncryptedData,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: Text(
                  'Show Encrypted Data',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              SizedBox(height: 24),
              // Output display - always visible when there's output
              if (_outPut.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    _outPut,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              // Encryption preview - only visible when show encrypted data is clicked
              if (_encryptionPrivew.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    border: Border.all(color: Colors.red),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Encryption Data (Base64):',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        _encryptionPrivew,
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveData() async {
    try {
      final key = _keyController.text;
      final value = _valueController.text;
      setState(() => _outPut = 'Encryption Loading');
      await storage.write(key: key, value: value);
      setState(() {
        _outPut =
            'Encryption Successfully\n\n'
            'Value:$value\n'
            'Key : $key\n\n';
      });
    } catch (e) {
      setState(() => _outPut = ' Error: $e');
    }
  }

  Future<void> _getData() async {
    try {
      final key = _keyController.text;
      setState(() => _outPut = 'Decryption Loading');
      final result = await storage.read(key: key);
      if (result == null) {
        setState(() => _outPut = 'Key is not valide');
        return;
      }
      setState(() {
        _outPut =
            ''
            'Decryption Successfully\n\n'
            'Result:$result\n'
            'Key : $key\n\n';
      });
    } catch (e) {
      setState(() => _outPut = ' Error: $e');
    }
  }

  Future<void> _showEncryptedData() async {
    try {
      final key = _keyController.text;

      // Get the raw encrypted value from SharedPreferences
      final encrypted = await storage.getEncryptedValue(key: key);

      if (encrypted == null) {
        setState(() {
          _outPut =
              '❌ لا توجد بيانات محفوظة بالمفتاح "$key"\n\n'
              'قم بتشفير البيانات أولاً باستخدام زر "Encryption Test"';
          _encryptionPrivew = '';
        });
        return;
      }

      setState(() {
        _encryptionPrivew = encrypted;
        _outPut =
            '👁️ هذه هي البيانات كما هي محفوظة!\n\n'
            '🔑 المفتاح: "$key"\n'
            '🔒 القيمة الأصلية: "${_valueController.text}"\n'
            '🔐 القيمة المشفرة: انظر الصندوق الأحمر أدناه\n\n'
            '💡 لاحظ:\n'
            '   • النص مشفر تماماً (Base64)\n'
            '   • الطول: ${encrypted.length} حرف\n'
            '   • لا يمكن قراءته بدون المفتاح من Keystore\n'
            '   • حتى لو حصل أحد على الملف، لن يفهم شيئاً!\n'
            '   • المفتاح محفوظ في Android Keystore (محمي بالهاردوير)';
      });
    } catch (e) {
      setState(() => _outPut = '❌ خطأ: $e');
    }
  }
}
