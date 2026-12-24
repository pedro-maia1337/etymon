package io.github.pedromaia1337.etymon

import android.content.Context
import org.json.JSONObject
import java.time.LocalDate
import java.time.temporal.ChronoUnit

/** Parte da palavra que cabe nos widgets. Lê o mesmo palavras.json do app. */
data class PalavraDoDia(
    val palavra: String,
    val classe: String,
    val resumo: String,
    val significado: String,
) {
    companion object {
        /** A mesma de lib/dados/calendario.dart; um teste confere. */
        private val lancamento = LocalDate.of(2026, 12, 24)

        /** Seção 3.1 da bíblia. Antes do lançamento, vale a palavra da estreia. */
        fun posicao(dia: LocalDate, total: Int): Int {
            val dias = ChronoUnit.DAYS.between(lancamento, dia).coerceAtLeast(0)
            return ((30 + dias) % total).toInt() + 1
        }

        fun ler(context: Context, dia: LocalDate): PalavraDoDia {
            val texto = context.assets.open("flutter_assets/palavras.json")
                .bufferedReader().use { it.readText() }
            val palavras = JSONObject(texto).getJSONArray("palavras")
            val p = palavras.getJSONObject(posicao(dia, palavras.length()) - 1)
            return PalavraDoDia(
                palavra = p.getString("palavra"),
                classe = p.getString("classe"),
                resumo = p.getString("resumo"),
                significado = p.getString("significado"),
            )
        }
    }
}
