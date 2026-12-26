package io.github.pedromaia1337.etymon

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import java.time.LocalDate
import java.time.ZoneId

/** Atualiza os widgets à meia-noite e quando a hora ou o fuso do celular muda. */
class TrocaDoDiaReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (!temWidget(context)) return
        programar(context)
        val espera = goAsync()
        CoroutineScope(Dispatchers.Default).launch {
            try {
                WidgetPalavra.atualizar(context)
            } finally {
                espera.finish()
            }
        }
    }

    companion object {
        private const val JANELA = 10 * 60 * 1000L

        /**
         * Sem permissão de alarme exato, o sistema pode levar até dez minutos.
         * Não acorda o celular: com a tela apagada, ninguém vê o widget.
         */
        fun programar(context: Context) {
            val meiaNoite = LocalDate.now().plusDays(1)
                .atStartOfDay(ZoneId.systemDefault()).toInstant().toEpochMilli()
            context.getSystemService(AlarmManager::class.java).setWindow(
                AlarmManager.RTC,
                meiaNoite,
                JANELA,
                PendingIntent.getBroadcast(
                    context,
                    0,
                    Intent(context, TrocaDoDiaReceiver::class.java),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
        }

        fun temWidget(context: Context): Boolean {
            val gerente = AppWidgetManager.getInstance(context) ?: return false
            return listOf(
                WidgetPequenoReceiver::class.java,
                WidgetMedioReceiver::class.java,
                WidgetBloqueioReceiver::class.java,
            ).any { gerente.getAppWidgetIds(ComponentName(context, it)).isNotEmpty() }
        }
    }
}
