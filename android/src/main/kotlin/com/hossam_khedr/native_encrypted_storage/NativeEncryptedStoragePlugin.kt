package com.hossam_khedr.native_encrypted_storage

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
// import io.flutter.plugin.common.MethodChannel.Result -- avoided to prevent conflict

import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

class NativeEncryptedStoragePlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
  
    private  val KEYSTORE_PROVIDER: String = "AndroidKeyStore"
    private val KEY_ALIAS = "native_encrypted_storage_key"
    private val PREFS_NAME = "native_encrypted_storage_prefs"
    private val TRANSFORMATION = "AES/GCM/NoPadding"
    private val GCM_TAG_LENGTH = 128
    private val IV_SIZE = 12

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "native_encrypted_storage/native")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when(call.method){
                "write"->{
                    val key = call.argument<String>("key")
                    val value = call.argument<String>("value")
                    if (key == null || value == null){
                        result.error("INVALID_ARGUMENT", "key and value required", null)
                        return
                    }
                    encryptAndSave(key, value)
                    result.success(true)
                }
                "read"->{
                    val key = call.argument<String>("key")
                    if (key == null){
                        result.error("INVALID_ARGUMENT", "key required", null)
                        return
                    }
                    val value = loadAndDecrypt(key)
                    result.success(value)
                }
                "delete"->{
                    val key = call.argument<String>("key")
                    if (key == null){
                        result.error("INVALID_ARGUMENT", "key required", null)
                        return
                    }
                    delete(key)
                    result.success(true)
                }
                "deleteAll" ->{
                    deleteAll()
                    result.success(true)
                }
                "containsKey" ->{
                    val key = call.argument<String>("key")
                    if (key == null){
                        result.error("INVALID_ARGUMENT", "key required", null)
                        return
                    }
                    val exists = containsKey(key)
                    result.success(exists)
                }
                "getAllKeys" ->{
                    val keys = getAllKeys()
                    result.success(keys)
                }
                "getEncryptedValue" ->{
                    val key = call.argument<String>("key")
                    if (key == null){
                        result.error("INVALID_ARGUMENT", "key required", null)
                        return
                    }
                    val encryptedValue = getEncryptedValue(key)
                    result.success(encryptedValue)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }catch (e: Exception){
            result.error("NATIVE_ERROR", e.message, null)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    // Encryption methods

    private  fun encryptAndSave(key: String, value: String){
        val secretKey = getOrCreateKey()
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE,secretKey)

        val iv = cipher.iv
        val encryptedBytes = cipher.doFinal(value.toByteArray(Charsets.UTF_8))

        val combined = ByteArray(iv.size + encryptedBytes.size)
        System.arraycopy(iv, 0, combined, 0, iv.size)
        System.arraycopy(encryptedBytes, 0, combined, iv.size, encryptedBytes.size)
         val encoded = Base64.encodeToString(combined, Base64.NO_WRAP)
        saveToPrefs(key, encoded)
    }

    private fun loadAndDecrypt(key: String): String?{
        val encoded = loadFromPrefs(key)?:return null
        val combined = Base64.decode(encoded, Base64.NO_WRAP)

        val iv = combined.copyOfRange(0,IV_SIZE)
        val encryptedBytes = combined.copyOfRange(IV_SIZE, combined.size)

        val secretKey = getOrCreateKey()
        val cipher = Cipher.getInstance(TRANSFORMATION)
        val spec = GCMParameterSpec(GCM_TAG_LENGTH, iv)
        cipher.init(Cipher.DECRYPT_MODE, secretKey, spec)

        val decryptedBytes = cipher.doFinal(encryptedBytes)
        return  String(decryptedBytes, Charsets.UTF_8)

    }

    private fun delete(key: String){
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().remove(key).apply()
    }

    private fun deleteAll(){
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().clear().apply()
    }

    private fun containsKey(key: String): Boolean{
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.contains(key)
    }

    private fun getAllKeys():List<String>{
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.all.keys.toList()
    }

    private fun getEncryptedValue(key: String): String?{
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getString(key, null)
    }

    // Keystore methods

    private fun getOrCreateKey(): SecretKey{
        val keyStore = KeyStore.getInstance(KEYSTORE_PROVIDER)
        keyStore.load (null)

        if (keyStore.containsAlias(KEY_ALIAS)){
            val entry = keyStore.getEntry(KEY_ALIAS,null)
            if (entry is KeyStore.SecretKeyEntry){
                return entry.secretKey
            }

        }
            return generateKey()
    }

    private fun generateKey(): SecretKey{
        val keyGenerator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES,
            KEYSTORE_PROVIDER
        )
        val keyGenParameterSpec = KeyGenParameterSpec.Builder(
            KEY_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .setRandomizedEncryptionRequired(true)
            .setUserAuthenticationRequired(false)
            .build()
        keyGenerator.init(keyGenParameterSpec)
        return keyGenerator.generateKey()
    }

    // SharedPreferences methods

    private fun saveToPrefs(key: String, value: String) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putString(key, value).apply()
    }

    private fun loadFromPrefs(key: String): String? {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getString(key, null)
    }
}
