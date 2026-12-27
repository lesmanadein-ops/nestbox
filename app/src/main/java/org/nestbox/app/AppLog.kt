package org.nestbox.app

import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.TimeUnit

object AppLog {
    private const val MAX_LINES = 250
    private val fmt = SimpleDateFormat("HH:mm:ss.SSS", Locale.ROOT)
    private val lines = ArrayDeque<String>()

    @Synchronized
    fun add(tag: String, msg: String) {
        if (lines.size >= MAX_LINES) lines.removeFirst()
        lines.addLast("${fmt.format(Date())} [$tag] $msg")
    }

    @Synchronized
    fun clear() {
        lines.clear()
    }

    @Synchronized
    fun dump(): String {
        val mem = if (lines.isEmpty()) "(belum ada event di AppLog)" else lines.joinToString("\n")
        val lc = try {
            val p = ProcessBuilder("logcat", "-d", "-t", "150", "-v", "time")
                .redirectErrorStream(true).start()
            val out = p.inputStream.bufferedReader().readText()
            p.waitFor(5, TimeUnit.SECONDS)
            out
        } catch (e: Exception) {
            "(gagal baca logcat: $e)"
        }
        return "=== Log Proses Nestbox ===\n$mem\n\n=== Logcat Terbaru (150 baris) ===\n$lc"
    }
}
