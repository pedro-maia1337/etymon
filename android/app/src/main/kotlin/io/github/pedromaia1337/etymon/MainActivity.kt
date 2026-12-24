package io.github.pedromaia1337.etymon

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var canal: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        canal = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "etymon/widget").apply {
            setMethodCallHandler { chamada, resposta ->
                if (chamada.method == "adicionar") {
                    resposta.success(pedirWidget())
                } else {
                    resposta.notImplemented()
                }
            }
        }
    }

    /** Toque no widget com o app já aberto. Fechado, ele já abre em T2. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action == ABRIR_HOJE) canal?.invokeMethod("abrirHoje", null)
    }

    /** Abre o pedido do sistema. Falso se a tela inicial não o aceita. */
    private fun pedirWidget(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val gerente = getSystemService(AppWidgetManager::class.java)
        return gerente.isRequestPinAppWidgetSupported &&
            gerente.requestPinAppWidget(
                ComponentName(this, WidgetPequenoReceiver::class.java),
                null,
                null,
            )
    }

    companion object {
        const val ABRIR_HOJE = "io.github.pedromaia1337.etymon.ABRIR_HOJE"
    }
}
