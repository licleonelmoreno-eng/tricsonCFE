package mx.com.tricson.tricson_cfe

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Intent
import android.os.Bundle
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

/**
 * Accessibility Service que permite a TRICSON CFE copiar datos
 * hacia los campos de AMobile (jal.mx.cfe.amobile) sin modificar
 * ni acceder a la base de datos interna de AMobile.
 *
 * TRICSON es siempre el sistema maestro. Los datos se leen desde
 * TRICSON y se escriben en la UI visible de AMobile, igual que
 * lo haría un técnico tecleando manualmente.
 */
class TricsonAccessibilityService : AccessibilityService() {

    companion object {
        const val AMOBILE_PACKAGE = "jal.mx.cfe.amobile"
        const val ACTION_FILL_FIELD = "mx.com.tricson.FILL_FIELD"
        const val EXTRA_FIELD_ID = "field_id"
        const val EXTRA_VALUE = "value"
        const val EXTRA_FOLIO = "folio_orden"
        const val EXTRA_RPU = "rpu"
        const val EXTRA_NUM_MEDIDOR = "numero_medidor"
        const val EXTRA_LECTURA = "lectura_actual"
        const val EXTRA_LATITUD = "latitud"
        const val EXTRA_LONGITUD = "longitud"

        // Datos pendientes de rellenar
        var datosPendientes: Map<String, String>? = null
        var servicioActivo: TricsonAccessibilityService? = null
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        servicioActivo = this
        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or
                    AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            packageNames = arrayOf(AMOBILE_PACKAGE)
            flags = AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS or
                    AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS
            notificationTimeout = 100
        }
        serviceInfo = info
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        if (event.packageName?.toString() != AMOBILE_PACKAGE) return

        val datos = datosPendientes ?: return
        val rootNode = rootInActiveWindow ?: return

        // Intentar rellenar campos visibles en la pantalla actual
        var algoCambiado = false
        for ((fieldId, valor) in datos) {
            if (rellenarCampo(rootNode, fieldId, valor)) {
                algoCambiado = true
            }
        }

        // Limpiar si ya se procesaron
        if (algoCambiado) {
            datosPendientes = null
        }

        rootNode.recycle()
    }

    /**
     * Busca un campo por ID de recurso o texto y lo rellena con el valor dado.
     * Retorna true si encontró y rellenó el campo.
     */
    private fun rellenarCampo(
        root: AccessibilityNodeInfo,
        fieldId: String,
        valor: String
    ): Boolean {
        // Buscar por resource-id
        val nodosPorId = root.findAccessibilityNodeInfosByViewId(
            "$AMOBILE_PACKAGE:id/$fieldId"
        )
        if (nodosPorId.isNotEmpty()) {
            val nodo = nodosPorId[0]
            if (nodo.isEditable) {
                val args = Bundle()
                args.putCharSequence(
                    AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE,
                    valor
                )
                nodo.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT, args)
                nodo.recycle()
                return true
            }
            nodo.recycle()
        }

        // Buscar por texto (hint/label)
        val nodosPorTexto = root.findAccessibilityNodeInfosByText(fieldId)
        if (nodosPorTexto.isNotEmpty()) {
            val nodo = nodosPorTexto[0]
            if (nodo.isEditable) {
                val args = Bundle()
                args.putCharSequence(
                    AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE,
                    valor
                )
                nodo.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT, args)
                nodo.recycle()
                return true
            }
            nodo.recycle()
        }
        return false
    }

    /**
     * Llamado desde Flutter via MethodChannel para iniciar el llenado.
     * Los datos se guardan en datosPendientes y se procesan en el
     * siguiente evento de accesibilidad de AMobile.
     */
    fun iniciarLlenado(datos: Map<String, String>) {
        datosPendientes = datos
    }

    override fun onInterrupt() {
        datosPendientes = null
    }

    override fun onDestroy() {
        servicioActivo = null
        super.onDestroy()
    }
}
