# 2026-12-16 — Reloj: diagnóstico del dictado (en qué paso se queda)
Estado: EN REVISIÓN (aprobado por Daniel en chat el 16-dic-2026: "ok")
Rama: cambio/2026-12-16-diagnostico-dictado
Foco AIDOG: SUMA — solo diagnóstico en el reloj; no toca dinero ni reglas.

## 1. Encargo
Daniel: el dictado del reloj no funciona ("no sale la tarjeta o dice que no respondió el iPhone"). No se encontró la causa leyendo el código; se agrega un renglón de diagnóstico para verla en campo.

## 2. Reporte de Xcode
- El inicio del reloj muestra hasta 5 líneas con hora: 1 grabado (KB) · 2 enviado por mensaje / iPhone no alcanzable: a la cola · mensaje falló → cola · cola entregada/falló · 3 iPhone recibió y procesa · 4 tarjeta lista / respondió con error · sin respuesta del iPhone.
- Archivos: `CaddieWatch Watch App/WatchModel.swift` (`diag`, `trace`), `CaddieWatch Watch App/ContentView.swift`.
- Verificado: build ✅. **No probado en el reloj**; no corrí los tests (no tocan este código).
- Lectura: si se queda en "2 …" sin "3", el iPhone no recibió/procesó el audio (app dormida o sin conexión); si llega "3" pero no "4", falla la transcripción/interpretación en el iPhone.

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 16-dic-2026 — Aprueba agregar el diagnóstico y subir a TestFlight.
