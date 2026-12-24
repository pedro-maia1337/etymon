package io.github.pedromaia1337.etymon

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.annotation.ColorRes
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.glance.ColorFilter
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.state.updateAppWidgetState
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Box
import androidx.glance.layout.ContentScale
import androidx.glance.layout.fillMaxSize
import androidx.glance.semantics.contentDescription
import androidx.glance.semantics.semantics
import androidx.glance.unit.ColorProvider
import java.time.LocalDate

/** C11 e C12. O tamanho dado pela tela inicial escolhe entre os dois. */
class WidgetPalavra : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) = provideContent {
        // Lido só para o widget se redesenhar quando o dia muda.
        currentState(DIA)
        Conteudo(LocalDate.now())
    }

    @Composable
    private fun Conteudo(hoje: LocalDate) {
        val context = LocalContext.current
        val tamanho = LocalSize.current
        val palavra = remember(hoje) { PalavraDoDia.ler(context, hoje) }
        val desenho = remember(palavra, tamanho) {
            DesenhoWidget(context, tamanho.width.value, tamanho.height.value).desenhar(palavra)
        }
        val abrir = Intent(context, MainActivity::class.java).setAction(MainActivity.ABRIR_HOJE)
        var base = GlanceModifier
            .fillMaxSize()
            .appWidgetBackground()
            .background(ColorProvider(R.color.campo))
            .clickable(actionStartActivity(abrir))
            .semantics { contentDescription = "${palavra.palavra}, ${palavra.resumo}" }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            base = base.cornerRadius(android.R.dimen.system_app_widget_background_radius)
        }
        Box(base) {
            Camada(ImageProvider(desenho.pastel), R.color.pastel_no_campo)
            Camada(ImageProvider(desenho.clara), R.color.sobre_campo)
        }
    }

    @SuppressLint("RestrictedApi")
    @Composable
    private fun Camada(desenho: ImageProvider, @ColorRes cor: Int) = Image(
        provider = desenho,
        contentDescription = null,
        contentScale = ContentScale.FillBounds,
        colorFilter = ColorFilter.tint(ColorProvider(cor)),
        modifier = GlanceModifier.fillMaxSize(),
    )

    companion object {
        private val DIA = longPreferencesKey("dia")

        /** Redesenha os widgets que mostram outro dia. */
        suspend fun atualizar(context: Context) {
            val hoje = LocalDate.now().toEpochDay()
            for (id in GlanceAppWidgetManager(context).getGlanceIds(WidgetPalavra::class.java)) {
                updateAppWidgetState(context, id) { it[DIA] = hoje }
                WidgetPalavra().update(context, id)
            }
        }
    }
}

abstract class PalavraReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget = WidgetPalavra()

    override fun onUpdate(
        context: Context,
        appWidgetManager: android.appwidget.AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        super.onUpdate(context, appWidgetManager, appWidgetIds)
        TrocaDoDiaReceiver.programar(context)
    }
}

/** C11 */
class WidgetPequenoReceiver : PalavraReceiver()

/** C12 */
class WidgetMedioReceiver : PalavraReceiver()
