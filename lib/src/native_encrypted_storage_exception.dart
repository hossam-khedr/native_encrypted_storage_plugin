class NativeEncryptedStorageException implements Exception {
  final String message;
  final String? code;

  NativeEncryptedStorageException(this.message, {this.code});

  @override
  String toString() {
    if (code != null) {
      return 'NativeEncryptedStorageException [$code]: $message';
    }
    return 'NativeEncryptedStorageException: $message';
  }
}
