package com.otkat.procamera

import android.Manifest
import android.app.Activity
import android.content.ContentValues
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.SurfaceTexture
import android.hardware.camera2.*
import android.hardware.camera2.params.MeteringRectangle
import android.media.ImageReader
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.provider.MediaStore
import android.view.Gravity
import android.view.Surface
import android.view.TextureView
import android.view.View
import android.widget.*
import java.io.OutputStream
import java.util.concurrent.Semaphore
import java.util.concurrent.TimeUnit
import kotlin.math.max
import kotlin.math.min

class MainActivity : Activity() {
    private lateinit var cameraManager: CameraManager
    private lateinit var preview: TextureView
    private lateinit var status: TextView
    private lateinit var isoLabel: TextView
    private lateinit var isoSeek: SeekBar
    private lateinit var exposureLabel: TextView
    private lateinit var exposureSeek: SeekBar
    private lateinit var lensButton: Button
    private lateinit var lookSpinner: Spinner

    private var cameraId: String? = null
    private var cameraIds: List<String> = emptyList()
    private var cameraIndex = 0
    private var characteristics: CameraCharacteristics? = null
    private var device: CameraDevice? = null
    private var session: CameraCaptureSession? = null
    private var imageReader: ImageReader? = null
    private var previewRequest: CaptureRequest.Builder? = null
    private var worker: HandlerThread? = null
    private var handler: Handler? = null
    private val lock = Semaphore(1)
    private var manualSensor = false
    private var isoRange: android.util.Range<Int>? = null
    private var exposureRange: android.util.Range<Long>? = null
    private var selectedIso = 100
    private var selectedExposureNs = 10_000_000L
    private var selectedLook = "Natural"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        cameraManager = getSystemService(CAMERA_SERVICE) as CameraManager
        buildInterface()
        if (checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
            startCamera()
        } else {
            requestPermissions(arrayOf(Manifest.permission.CAMERA), 10)
        }
    }

    private fun buildInterface() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(16, 12, 16, 12)
            setBackgroundColor(0xFF111318.toInt())
        }
        status = TextView(this).apply {
            text = "OTKAT PRO CAMERA • initializing"
            setTextColor(0xFFFFD43B.toInt())
            textSize = 14f
            gravity = Gravity.CENTER_VERTICAL
        }
        root.addView(status, LinearLayout.LayoutParams(-1, 42))
        preview = TextureView(this)
        root.addView(preview, LinearLayout.LayoutParams(-1, 0, 1f))

        val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER }
        lensButton = Button(this).apply { text = "Switch lens"; setOnClickListener { switchCamera() } }
        row.addView(lensButton, LinearLayout.LayoutParams(0, 52, 1f))
        val capture = Button(this).apply {
            text = "●  CAPTURE"
            setTextColor(0xFF171717.toInt())
            setBackgroundColor(0xFFFFD43B.toInt())
            setOnClickListener { capturePhoto() }
        }
        row.addView(capture, LinearLayout.LayoutParams(0, 52, 1f))
        root.addView(row)

        isoLabel = label("ISO — waiting for camera")
        root.addView(isoLabel)
        isoSeek = SeekBar(this).apply {
            max = 1000
            isEnabled = false
            setOnSeekBarChangeListener(sliderListener { progress ->
                val range = isoRange ?: return@sliderListener
                selectedIso = range.lower + ((range.upper - range.lower) * progress / 1000)
                isoLabel.text = "ISO  $selectedIso"
                updateRepeating()
            })
        }
        root.addView(isoSeek)

        exposureLabel = label("Shutter — waiting for camera")
        root.addView(exposureLabel)
        exposureSeek = SeekBar(this).apply {
            max = 1000
            isEnabled = false
            setOnSeekBarChangeListener(sliderListener { progress ->
                val range = exposureRange ?: return@sliderListener
                selectedExposureNs = range.lower + ((range.upper - range.lower) * progress / 1000)
                exposureLabel.text = "Shutter  " + formatExposure(selectedExposureNs)
                updateRepeating()
            })
        }
        root.addView(exposureSeek)

        val looks = listOf("Natural", "Film Warm", "Film Fade", "Mono", "Cinematic")
        lookSpinner = Spinner(this).apply {
            adapter = ArrayAdapter(this@MainActivity, android.R.layout.simple_spinner_dropdown_item, looks)
            setSelection(0)
            onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
                override fun onNothingSelected(parent: AdapterView<*>?) {}
                override fun onItemSelected(parent: AdapterView<*>?, view: View?, position: Int, id: Long) {
                    selectedLook = looks[position]
                }
            }
        }
        root.addView(label("LOOK / FILTER"))
        root.addView(lookSpinner, LinearLayout.LayoutParams(-1, 48))
        root.addView(label("Manual controls are enabled only when the active camera reports support."))
        setContentView(root)
    }

    private fun label(value: String) = TextView(this).apply {
        text = value
        setTextColor(0xFFE7E8EC.toInt())
        textSize = 13f
        setPadding(2, 8, 2, 2)
    }

    private fun sliderListener(action: (Int) -> Unit) = object : SeekBar.OnSeekBarChangeListener {
        override fun onProgressChanged(seekBar: SeekBar?, progress: Int, fromUser: Boolean) { if (fromUser) action(progress) }
        override fun onStartTrackingTouch(seekBar: SeekBar?) {}
        override fun onStopTrackingTouch(seekBar: SeekBar?) {}
    }

    private fun startCamera() {
        if (!preview.isAvailable) {
            preview.surfaceTextureListener = object : TextureView.SurfaceTextureListener {
                override fun onSurfaceTextureAvailable(surface: SurfaceTexture, width: Int, height: Int) = openFirstCamera()
                override fun onSurfaceTextureSizeChanged(surface: SurfaceTexture, width: Int, height: Int) { configureSession() }
                override fun onSurfaceTextureDestroyed(surface: SurfaceTexture) = true
                override fun onSurfaceTextureUpdated(surface: SurfaceTexture) {}
            }
        } else openFirstCamera()
    }

    private fun openFirstCamera() {
        try {
            cameraIds = cameraManager.cameraIdList.filter { id ->
                val facing = cameraManager.getCameraCharacteristics(id).get(CameraCharacteristics.LENS_FACING)
                facing == CameraCharacteristics.LENS_FACING_BACK
            }.ifEmpty { cameraManager.cameraIdList.toList() }
            if (cameraIds.isEmpty()) {
                status.text = "No camera found"
                return
            }
            cameraIndex = 0
            openCamera(cameraIds[cameraIndex])
        } catch (e: Exception) {
            status.text = "Camera error: ${e.message}"
        }
    }

    private fun switchCamera() {
        if (cameraIds.isEmpty()) return
        cameraIndex = (cameraIndex + 1) % cameraIds.size
        closeCamera()
        openCamera(cameraIds[cameraIndex])
    }

    private fun openCamera(id: String) {
        if (checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) return
        try {
            worker = HandlerThread("OtkatCamera").also { it.start() }
            handler = Handler(worker!!.looper)
            cameraId = id
            characteristics = cameraManager.getCameraCharacteristics(id)
            val chars = characteristics!!
            val caps = chars.get(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES) ?: intArrayOf()
            manualSensor = caps.contains(CameraCharacteristics.REQUEST_AVAILABLE_CAPABILITIES_MANUAL_SENSOR)
            isoRange = if (manualSensor) chars.get(CameraCharacteristics.SENSOR_INFO_SENSITIVITY_RANGE) else null
            exposureRange = if (manualSensor) chars.get(CameraCharacteristics.SENSOR_INFO_EXPOSURE_TIME_RANGE) else null
            val focalLengths = chars.get(CameraCharacteristics.LENS_INFO_AVAILABLE_FOCAL_LENGTHS)?.joinToString(", ") { "%.1fmm".format(it) } ?: "focal length unknown"
            selectedIso = isoRange?.lower ?: 100
            selectedExposureNs = exposureRange?.lower?.coerceAtLeast(1_000_000L) ?: 10_000_000L
            isoSeek.isEnabled = isoRange != null
            exposureSeek.isEnabled = exposureRange != null
            isoLabel.text = if (isoRange != null) "ISO  $selectedIso — ${isoRange!!.lower}–${isoRange!!.upper}" else "ISO  Not supported by this camera"
            exposureLabel.text = if (exposureRange != null) "Shutter  ${formatExposure(selectedExposureNs)}" else "Shutter  Not supported by this camera"
            status.text = "Camera ${cameraIndex + 1}/${cameraIds.size} • ${if (manualSensor) "Manual sensor supported" else "Auto exposure only"} • $focalLengths"
            cameraManager.openCamera(id, object : CameraDevice.StateCallback() {
                override fun onOpened(camera: CameraDevice) {
                    device = camera
                    configureSession()
                }
                override fun onDisconnected(camera: CameraDevice) { camera.close(); device = null }
                override fun onError(camera: CameraDevice, error: Int) {
                    camera.close(); device = null
                    runOnUiThread { status.text = "Camera open failed ($error)" }
                }
            }, handler)
        } catch (e: Exception) {
            status.text = "Unable to open camera: ${e.message}"
        }
    }

    private fun configureSession() {
        val camera = device ?: return
        val texture = preview.surfaceTexture ?: return
        try {
            val width = max(640, preview.width)
            val height = max(480, preview.height)
            texture.setDefaultBufferSize(width, height)
            val previewSurface = Surface(texture)
            val outputSizes = characteristics?.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP)
                ?.getOutputSizes(android.graphics.ImageFormat.JPEG)
            val jpegSize = outputSizes?.minByOrNull { size ->
                kotlin.math.abs(size.width - 1920) + kotlin.math.abs(size.height - 1080)
            } ?: android.util.Size(1280, 720)
            val jpeg = ImageReader.newInstance(jpegSize.width, jpegSize.height, android.graphics.ImageFormat.JPEG, 2)
            imageReader?.close()
            imageReader = jpeg
            jpeg.setOnImageAvailableListener({ reader ->
                val image = reader.acquireLatestImage() ?: return@setOnImageAvailableListener
                val bytes = image.planes[0].buffer.let { buffer -> ByteArray(buffer.remaining()).also(buffer::get) }
                image.close()
                saveCapture(bytes)
            }, handler)
            camera.createCaptureSession(listOf(previewSurface, jpeg.surface), object : CameraCaptureSession.StateCallback() {
                override fun onConfigured(cameraCaptureSession: CameraCaptureSession) {
                    session = cameraCaptureSession
                    previewRequest = camera.createCaptureRequest(CameraDevice.TEMPLATE_PREVIEW).apply {
                        addTarget(previewSurface)
                        set(CaptureRequest.CONTROL_AF_MODE, CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE)
                    }
                    updateRepeating()
                }
                override fun onConfigureFailed(cameraCaptureSession: CameraCaptureSession) {
                    runOnUiThread { status.text = "Could not configure camera preview" }
                }
            }, handler)
        } catch (e: Exception) {
            runOnUiThread { status.text = "Preview error: ${e.message}" }
        }
    }

    private fun updateRepeating() {
        val builder = previewRequest ?: return
        val activeSession = session ?: return
        try {
            if (manualSensor && isoRange != null && exposureRange != null) {
                builder.set(CaptureRequest.CONTROL_AE_MODE, CaptureRequest.CONTROL_AE_MODE_OFF)
                builder.set(CaptureRequest.SENSOR_SENSITIVITY, selectedIso.coerceIn(isoRange!!.lower, isoRange!!.upper))
                builder.set(CaptureRequest.SENSOR_EXPOSURE_TIME, selectedExposureNs.coerceIn(exposureRange!!.lower, exposureRange!!.upper))
            } else {
                builder.set(CaptureRequest.CONTROL_AE_MODE, CaptureRequest.CONTROL_AE_MODE_ON)
            }
            activeSession.setRepeatingRequest(builder.build(), null, handler)
        } catch (e: CameraAccessException) {
            runOnUiThread { status.text = "Camera control unavailable: ${e.message}" }
        }
    }

    private fun capturePhoto() {
        val camera = device ?: return
        val activeSession = session ?: return
        val reader = imageReader ?: return
        try {
            val request = camera.createCaptureRequest(CameraDevice.TEMPLATE_STILL_CAPTURE).apply {
                addTarget(reader.surface)
                set(CaptureRequest.CONTROL_AF_MODE, CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE)
                set(CaptureRequest.JPEG_ORIENTATION, jpegOrientation())
                if (manualSensor && isoRange != null && exposureRange != null) {
                    set(CaptureRequest.CONTROL_AE_MODE, CaptureRequest.CONTROL_AE_MODE_OFF)
                    set(CaptureRequest.SENSOR_SENSITIVITY, selectedIso.coerceIn(isoRange!!.lower, isoRange!!.upper))
                    set(CaptureRequest.SENSOR_EXPOSURE_TIME, selectedExposureNs.coerceIn(exposureRange!!.lower, exposureRange!!.upper))
                } else set(CaptureRequest.CONTROL_AE_MODE, CaptureRequest.CONTROL_AE_MODE_ON)
            }
            activeSession.capture(request.build(), object : CameraCaptureSession.CaptureCallback() {
                override fun onCaptureFailed(session: CameraCaptureSession, request: CaptureRequest, failure: CaptureFailure) {
                    runOnUiThread { status.text = "Capture failed" }
                }
            }, handler)
        } catch (e: Exception) {
            status.text = "Capture error: ${e.message}"
        }
    }

    private fun saveCapture(bytes: ByteArray) {
        var bitmap: Bitmap? = null
        var filtered: Bitmap? = null
        try {
            val stamp = System.currentTimeMillis()
            insertJpeg("OTKAT_$stamp.jpg", bytes)
            if (selectedLook == "Natural") {
                runOnUiThread { status.text = "Original photo saved" }
                return
            }
            bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                ?: throw IllegalStateException("Camera returned an unreadable JPEG")
            filtered = applyLook(bitmap, selectedLook)
            val output = java.io.ByteArrayOutputStream()
            filtered.compress(Bitmap.CompressFormat.JPEG, 94, output)
            insertJpeg("OTKAT_${selectedLook.replace(" ", "_")}_$stamp.jpg", output.toByteArray())
            runOnUiThread { status.text = "Saved original + ${selectedLook} copy" }
        } catch (e: Exception) {
            runOnUiThread { status.text = "Save failed: ${e.message}" }
        } finally {
            if (filtered != null && filtered !== bitmap && !filtered.isRecycled) filtered.recycle()
            if (bitmap != null && !bitmap.isRecycled) bitmap.recycle()
        }
    }

    private fun insertJpeg(name: String, bytes: ByteArray): android.net.Uri {
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, name)
            put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
            if (Build.VERSION.SDK_INT >= 29) put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/OTKAT Pro Camera")
        }
        val uri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            ?: throw IllegalStateException("Could not create photo in gallery")
        try {
            val stream: OutputStream = contentResolver.openOutputStream(uri)
                ?: throw IllegalStateException("Could not open photo output stream")
            stream.use { it.write(bytes) }
            return uri
        } catch (e: Exception) {
            contentResolver.delete(uri, null, null)
            throw e
        }
    }

    private fun jpegOrientation(): Int {
        val sensorOrientation = characteristics?.get(CameraCharacteristics.SENSOR_ORIENTATION) ?: 0
        val displayDegrees = when (windowManager.defaultDisplay.rotation) {
            Surface.ROTATION_90 -> 90
            Surface.ROTATION_180 -> 180
            Surface.ROTATION_270 -> 270
            else -> 0
        }
        val facing = characteristics?.get(CameraCharacteristics.LENS_FACING)
        return if (facing == CameraCharacteristics.LENS_FACING_FRONT) {
            (sensorOrientation + displayDegrees) % 360
        } else {
            (sensorOrientation - displayDegrees + 360) % 360
        }
    }

    private fun applyLook(source: Bitmap, look: String): Bitmap {
        if (look == "Natural") return source
        val matrix = when (look) {
            "Mono" -> ColorMatrix().apply { setSaturation(0f) }
            "Film Warm" -> ColorMatrix(floatArrayOf(
                1.08f, 0f, 0f, 0f, 10f,
                0f, 1.02f, 0f, 0f, 3f,
                0f, 0f, 0.90f, 0f, -2f,
                0f, 0f, 0f, 1f, 0f
            ))
            "Film Fade" -> ColorMatrix(floatArrayOf(
                0.88f, 0f, 0f, 0f, 22f,
                0f, 0.88f, 0f, 0f, 22f,
                0f, 0f, 0.88f, 0f, 22f,
                0f, 0f, 0f, 1f, 0f
            ))
            else -> ColorMatrix(floatArrayOf(
                1.18f, 0f, 0f, 0f, 0f,
                0f, 1.08f, 0f, 0f, 0f,
                0f, 0f, 0.98f, 0f, 0f,
                0f, 0f, 0f, 1f, 0f
            ))
        }
        val result = Bitmap.createBitmap(source.width, source.height, Bitmap.Config.ARGB_8888)
        val canvas = android.graphics.Canvas(result)
        val paint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply { colorFilter = ColorMatrixColorFilter(matrix) }
        canvas.drawBitmap(source, 0f, 0f, paint)
        return result
    }

    private fun formatExposure(ns: Long): String {
        val seconds = ns / 1_000_000_000.0
        return if (seconds >= 1.0) String.format("%.2fs", seconds) else "1/${(1.0 / seconds).toInt().coerceAtLeast(1)}s"
    }

    private fun closeCamera() {
        try { session?.close(); session = null } catch (_: Exception) {}
        try { device?.close(); device = null } catch (_: Exception) {}
        try { imageReader?.close(); imageReader = null } catch (_: Exception) {}
        try { worker?.quitSafely(); worker?.join(500); worker = null; handler = null } catch (_: Exception) {}
    }

    override fun onResume() {
        super.onResume()
        if (::preview.isInitialized && checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED && device == null) startCamera()
    }

    override fun onPause() {
        closeCamera()
        super.onPause()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 10 && grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) startCamera()
        else status.text = "Camera permission is required to take photos"
    }
}
