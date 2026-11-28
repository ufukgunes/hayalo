package com.guneslabs.hayalo

import android.media.Image
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Writes the RGBA frames Dart renders into an H.264 MP4 (the shareable clip,
 * lib/src/data/clip_writer.dart): MediaCodec fed YUV images, MediaMuxer for
 * the file. All work runs on one background thread, one clip at a time.
 */
class ClipWriter : MethodChannel.MethodCallHandler {
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    // Only touched on the worker thread.
    private var clip: Clip? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> {
                val path = call.argument<String>("path")
                val width = call.argument<Int>("width")
                val height = call.argument<Int>("height")
                val fps = call.argument<Int>("fps")
                if (path == null || width == null || height == null || fps == null) {
                    result.error("clip", "bad arguments", null)
                    return
                }
                work(result) {
                    clip?.cancel()
                    clip = null
                    clip = Clip(path, width, height, fps)
                }
            }
            "frame" -> {
                val rgba = call.arguments as? ByteArray
                if (rgba == null) {
                    result.error("clip", "no frame", null)
                    return
                }
                work(result) { (clip ?: error("no clip")).add(rgba) }
            }
            "finish" -> work(result) {
                val current = clip ?: error("no clip")
                clip = null
                current.finish()
            }
            "cancel" -> work(result) {
                clip?.cancel()
                clip = null
            }
            else -> result.notImplemented()
        }
    }

    private fun work(result: MethodChannel.Result, task: () -> Unit) {
        worker.execute {
            try {
                task()
                main.post { result.success(null) }
            } catch (e: Exception) {
                val message = e.toString()
                main.post { result.error("clip", message, null) }
            }
        }
    }
}

private const val TIMEOUT_US = 10_000L

private class Clip(
    private val path: String,
    private val width: Int,
    private val height: Int,
    private val fps: Int,
) {
    private val codec: MediaCodec
    private val muxer: MediaMuxer
    private val info = MediaCodec.BufferInfo()
    private var track = -1
    private var frames = 0L
    private var closed = false
    private val row = ByteArray(width)

    init {
        require(width % 2 == 0 && height % 2 == 0) { "odd size" }
        val mime = MediaFormat.MIMETYPE_VIDEO_AVC
        val format = MediaFormat.createVideoFormat(mime, width, height).apply {
            setInteger(
                MediaFormat.KEY_COLOR_FORMAT,
                MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible,
            )
            setInteger(MediaFormat.KEY_BIT_RATE, 4_000_000)
            setInteger(MediaFormat.KEY_FRAME_RATE, fps)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1)
        }
        codec = MediaCodec.createEncoderByType(mime)
        try {
            val video = codec.codecInfo.getCapabilitiesForType(mime).videoCapabilities
            require(video.isSizeSupported(width, height)) { "size not supported" }
            codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            codec.start()
        } catch (e: Exception) {
            codec.release()
            throw e
        }
        File(path).delete()
        muxer = try {
            MediaMuxer(path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
        } catch (e: Exception) {
            codec.stop()
            codec.release()
            throw e
        }
    }

    fun add(rgba: ByteArray) {
        try {
            require(rgba.size == width * height * 4) { "frame size" }
            val index = inputBuffer()
            val image = codec.getInputImage(index) ?: error("no input image")
            writeYuv(rgba, image)
            codec.queueInputBuffer(index, 0, width * height * 3 / 2, timeUs(frames), 0)
            frames++
            drain(false)
        } catch (e: Exception) {
            cancel()
            throw e
        }
    }

    fun finish() {
        try {
            val index = inputBuffer()
            codec.queueInputBuffer(
                index, 0, 0, timeUs(frames), MediaCodec.BUFFER_FLAG_END_OF_STREAM,
            )
            drain(true)
            close()
        } catch (e: Exception) {
            cancel()
            throw e
        }
    }

    fun cancel() {
        close()
        File(path).delete()
    }

    private fun timeUs(frame: Long) = frame * 1_000_000L / fps

    private fun inputBuffer(): Int {
        repeat(500) {
            val index = codec.dequeueInputBuffer(TIMEOUT_US)
            if (index >= 0) return index
            drain(false)
        }
        error("encoder stalled")
    }

    /** Moves encoded samples into the file; with [end], until the last one. */
    private fun drain(end: Boolean) {
        var waits = 0
        while (true) {
            val index = codec.dequeueOutputBuffer(info, if (end) TIMEOUT_US else 0)
            when {
                index == MediaCodec.INFO_TRY_AGAIN_LATER -> {
                    if (!end) return
                    if (++waits > 500) error("encoder stalled")
                }
                index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                    check(track < 0) { "format changed twice" }
                    track = muxer.addTrack(codec.outputFormat)
                    muxer.start()
                }
                index >= 0 -> {
                    val buffer = codec.getOutputBuffer(index) ?: error("no output")
                    val config = info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0
                    if (!config && info.size > 0) {
                        check(track >= 0) { "sample before format" }
                        buffer.position(info.offset)
                        buffer.limit(info.offset + info.size)
                        muxer.writeSampleData(track, buffer, info)
                    }
                    codec.releaseOutputBuffer(index, false)
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
                }
            }
        }
    }

    /** RGBA to YUV 4:2:0 (BT.601, video range), whatever the plane layout. */
    private fun writeYuv(rgba: ByteArray, image: Image) {
        val planes = image.planes
        val y = planes[0]
        val yBuffer = y.buffer
        for (r in 0 until height) {
            var s = r * width * 4
            for (c in 0 until width) {
                val red = rgba[s].toInt() and 0xFF
                val green = rgba[s + 1].toInt() and 0xFF
                val blue = rgba[s + 2].toInt() and 0xFF
                row[c] = (((66 * red + 129 * green + 25 * blue + 128) shr 8) + 16).toByte()
                s += 4
            }
            if (y.pixelStride == 1) {
                yBuffer.position(r * y.rowStride)
                yBuffer.put(row, 0, width)
            } else {
                for (c in 0 until width) {
                    yBuffer.put(r * y.rowStride + c * y.pixelStride, row[c])
                }
            }
        }
        val u = planes[1]
        val v = planes[2]
        val uBuffer = u.buffer
        val vBuffer = v.buffer
        for (r in 0 until height / 2) {
            for (c in 0 until width / 2) {
                // Average of the 2×2 block.
                var red = 0
                var green = 0
                var blue = 0
                for (dy in 0..1) {
                    var s = ((2 * r + dy) * width + 2 * c) * 4
                    for (dx in 0..1) {
                        red += rgba[s].toInt() and 0xFF
                        green += rgba[s + 1].toInt() and 0xFF
                        blue += rgba[s + 2].toInt() and 0xFF
                        s += 4
                    }
                }
                red = red shr 2
                green = green shr 2
                blue = blue shr 2
                val cb = ((-38 * red - 74 * green + 112 * blue + 128) shr 8) + 128
                val cr = ((112 * red - 94 * green - 18 * blue + 128) shr 8) + 128
                uBuffer.put(r * u.rowStride + c * u.pixelStride, cb.toByte())
                vBuffer.put(r * v.rowStride + c * v.pixelStride, cr.toByte())
            }
        }
    }

    private fun close() {
        if (closed) return
        closed = true
        try {
            codec.stop()
        } catch (_: Exception) {
        }
        codec.release()
        try {
            if (track >= 0) muxer.stop()
        } catch (_: Exception) {
        }
        muxer.release()
    }
}
