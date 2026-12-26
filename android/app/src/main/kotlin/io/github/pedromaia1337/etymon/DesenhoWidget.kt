package io.github.pedromaia1337.etymon

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Typeface
import java.text.Normalizer
import kotlin.math.PI
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

/**
 * Desenha C11, C12 e C16 (seção 9.9 da bíblia). É um desenho, e não texto do
 * sistema, porque o widget do Android não aceita as fontes do app.
 *
 * São duas camadas brancas, coloridas depois pelo sistema: assim o tema claro e
 * o escuro se alternam sem redesenhar. C16, sem fundo, usa só a clara, sem
 * colorir, com uma sombra que separa o texto do papel de parede.
 */
class DesenhoWidget(
    context: Context,
    larguraDp: Float,
    alturaDp: Float,
    private val bloqueio: Boolean = false,
) {
    private val densidade = context.resources.displayMetrics.density
    private val medio = bloqueio || larguraDp >= 250
    private val alturaBase = if (bloqueio) 110f else 158f

    /** O desenho cresce ou diminui por igual até caber na área dada. */
    private val escala =
        min(larguraDp / (if (medio) 338f else 158f), alturaDp / alturaBase).coerceAtLeast(.6f)
    private val largura = larguraDp / escala
    private val altura = alturaDp / escala

    /** Em `sobreCampo`. */
    val clara = novaCamada(larguraDp, alturaDp)

    /** Em `pastelNoCampo`. */
    val pastel by lazy { novaCamada(larguraDp, alturaDp) }

    private val naClara = tela(clara)
    private val noPastel by lazy { tela(pastel) }

    private val garamond = fonte(context, "EBGaramond-Regular")
    private val italico = fonte(context, "EBGaramond-Italic")
    private val commissioner = fonte(context, "Commissioner-Regular")

    fun desenhar(p: PalavraDoDia): DesenhoWidget {
        val letra = inicial(p.palavra)
        val util = largura - 2 * MARGEM
        if (bloqueio) {
            val (pincel, linhas) = ajustar(p.resumo, italico, 19f, util, 2)
            val topo = (altura - 54 - linhas.size * 24) / 2
            linha(naClara, p.palavra, garamond, 44f, 50f, topo, util)
            linhas.forEachIndexed { i, l -> escrever(naClara, l, pincel, 24f, topo + 54 + i * 24) }
        } else if (medio) {
            caneluras(letra, x = largura - 112, larg = 112f, alt = 76f, sulcos = 27, alturaLetra = 54f)
            // Sobra de altura: metade acima do texto.
            val topo = 16 + (altura - 158) / 2
            linha(naClara, p.palavra, garamond, 32f, 36f, topo, util - 100)
            linha(noPastel, p.classe, commissioner, 14f, 20f, topo + 38, util - 100)
            linha(naClara, p.resumo, italico, 15f, 20f, topo + 62, util)
            paragrafo(naClara, p.significado, garamond, 14f, 19f, topo + 84, util, 2)
        } else {
            // Sobra de altura: a faixa da letra cresce.
            val faixa = altura - 104
            caneluras(letra, x = 0f, larg = largura, alt = faixa, sulcos = 33, alturaLetra = min(faixa * .7f, 80f))
            linha(naClara, p.palavra, garamond, 22f, 26f, faixa + 6, util)
            paragrafo(noPastel, p.resumo, italico, 14f, 18f, faixa + 32, util, 3)
        }
        return this
    }

    private fun novaCamada(larguraDp: Float, alturaDp: Float) = Bitmap.createBitmap(
        (larguraDp * densidade).toInt().coerceAtLeast(1),
        (alturaDp * densidade).toInt().coerceAtLeast(1),
        Bitmap.Config.ARGB_8888,
    )

    private fun tela(camada: Bitmap) =
        Canvas(camada).apply { scale(densidade * escala, densidade * escala) }

    private fun fonte(context: Context, nome: String) =
        Typeface.createFromAsset(context.assets, "flutter_assets/assets/fontes/$nome.ttf")

    /** Seção 9.2: sulcos que se fecham nas bordas, com a letra onde engrossam. */
    private fun caneluras(
        letra: String,
        x: Float,
        larg: Float,
        alt: Float,
        sulcos: Int,
        alturaLetra: Float,
    ) {
        val abertura = 77 * PI / 180
        val raio = larg / 2 / sin(abertura)
        fun borda(i: Int) =
            (x + larg / 2 + raio * sin(-abertura + 2 * abertura * i / sulcos)).toFloat()

        val fio = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            alpha = 82 // 32%
            strokeWidth = 1f
        }
        val barras = Path()
        for (i in 0 until sulcos) {
            val centro = (borda(i) + borda(i + 1)) / 2
            val meia = (borda(i + 1) - borda(i)) * .31f
            noPastel.drawLine(centro, 0f, centro, alt, fio)
            barras.addRect(centro - meia, 0f, centro + meia, alt, Path.Direction.CW)
        }
        noPastel.save()
        noPastel.clipPath(barras)
        // A letra inteira cabe na faixa, com a cauda do Q e do J.
        val (acima, abaixo) = alcance(letra)
        val corpo = min(alturaLetra / .65f, alt / (acima + abaixo))
        val pincel = pincel(garamond, corpo)
        noPastel.drawText(
            letra,
            x + (larg - pincel.measureText(letra)) / 2,
            max(acima * corpo, min((alt + alturaLetra) / 2, alt - abaixo * corpo)),
            pincel,
        )
        noPastel.restore()
    }

    private fun pincel(fonte: Typeface, tamanho: Float) =
        Paint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG).apply {
            color = Color.WHITE
            typeface = fonte
            textSize = tamanho
            if (bloqueio) setShadowLayer(4f, 0f, 1f, SOMBRA)
        }

    /** Uma linha, que diminui se não couber. */
    private fun linha(
        em: Canvas,
        texto: String,
        fonte: Typeface,
        tamanho: Float,
        alturaLinha: Float,
        topo: Float,
        cabe: Float,
    ) {
        val pincel = pincel(fonte, tamanho)
        val largura = pincel.measureText(texto)
        if (largura > cabe) pincel.textSize = tamanho * cabe / largura
        escrever(em, texto, pincel, alturaLinha, topo)
    }

    private fun paragrafo(
        em: Canvas,
        texto: String,
        fonte: Typeface,
        tamanho: Float,
        alturaLinha: Float,
        topo: Float,
        cabe: Float,
        maximo: Int,
    ) {
        val (pincel, linhas) = ajustar(texto, fonte, tamanho, cabe, maximo)
        linhas.forEachIndexed { i, l -> escrever(em, l, pincel, alturaLinha, topo + i * alturaLinha) }
    }

    /** Quebra em até [maximo] linhas. */
    private fun ajustar(
        texto: String,
        fonte: Typeface,
        tamanho: Float,
        cabe: Float,
        maximo: Int,
    ): Pair<Paint, List<String>> {
        val pincel = pincel(fonte, tamanho)
        var linhas = quebrar(texto, pincel, cabe)
        // Diminui um pouco antes de cortar.
        while (linhas.size > maximo && pincel.textSize > tamanho * .8f) {
            pincel.textSize -= .5f
            linhas = quebrar(texto, pincel, cabe)
        }
        if (linhas.size > maximo) {
            linhas = linhas.take(maximo - 1) + "${linhas[maximo - 1]}…"
        }
        return pincel to linhas
    }

    private fun quebrar(texto: String, pincel: Paint, cabe: Float): List<String> {
        val linhas = mutableListOf("")
        for (palavra in texto.split(' ')) {
            val junto = "${linhas.last()} $palavra".trim()
            if (linhas.last().isEmpty() || pincel.measureText(junto) <= cabe) {
                linhas[linhas.lastIndex] = junto
            } else {
                linhas += palavra
            }
        }
        return linhas
    }

    private fun escrever(em: Canvas, texto: String, pincel: Paint, alturaLinha: Float, topo: Float) {
        val m = pincel.fontMetrics
        em.drawText(texto, MARGEM, topo + (alturaLinha - m.ascent - m.descent) / 2, pincel)
    }

    private companion object {
        const val MARGEM = 16f

        /** Preto a 50%. */
        const val SOMBRA = 0x80000000.toInt()

        /** Acima e abaixo da linha de base, como em `caneluras.dart`. */
        fun alcance(letra: String): Pair<Float, Float> = when (letra) {
            "A" -> .686f to .005f
            "J" -> .653f to .2f
            "Q" -> .664f to .248f
            "T" -> .694f to .005f
            "Z" -> .676f to .005f
            else -> .664f to .023f
        }

        /** Primeira letra, em maiúscula e sem acento. */
        fun inicial(palavra: String): String =
            Normalizer.normalize(palavra.take(1).uppercase(), Normalizer.Form.NFD).take(1)
    }
}
