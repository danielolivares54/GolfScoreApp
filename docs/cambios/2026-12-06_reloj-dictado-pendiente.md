# 2026-12-06 — Reloj: el dictado sin iPhone no se pierde, y se ve si el hoyo llega
Estado: EN REVISIÓN (aprobado por Daniel en chat el 6-dic-2026: "ok arréglalo", después de la revisión del código del reloj)
Rama: cambio/2026-12-06-reloj-dictado-pendiente
Foco AIDOG: SUMA — cumple el punto 6 de `docs/WATCH_EXPERIENCIA_MATCH_SPEC.md` ("sin iPhone cerca el reloj guarda la frase en cola"); no cambia reglas de golf.

## 1. Encargo

**Lo entendido antes de tocar el reloj** (spec, brief y contrato leídos): el reloj solo graba, pinta la tarjeta que le manda el iPhone y manda órdenes; el iPhone interpreta; nada se anota sin tocar Aceptar. Sin iPhone cerca, el reloj encola la frase.

**Problema 1 (causa leída en el código):** `WatchModel.init` cancela **todos** los envíos de audio pendientes cada vez que se abre la app del reloj (`outstandingFileTransfers.forEach { $0.cancel() }`). Un dictado hecho sin iPhone se pierde en cuanto se reabre la app del reloj. Además no queda registro de lo pendiente, y con la sesión sin activar la grabación se descarta.

**Problema 2 (causa NO confirmada):** el reloj abre con el hoyo inicial. Hipótesis sin verificar: (a) el iPhone no avanza su hoyo en pantalla y el reloj muestra ese, (b) contextos nuevos que el reloj no puede leer por versiones distintas, (c) envíos que fallan en silencio.

**Qué se hace**
1. **Guardar cada dictado hecho sin iPhone** en una carpeta permanente del reloj (`PendingDictationStore`, en `WatchShared/`, con pruebas) hasta que el sistema confirme la entrega (`didFinish fileTransfer`). Ya no se cancelan los envíos al abrir; solo se descartan los pendientes de más de 24 horas.
2. **Reenviar** los pendientes que no tengan envío en curso cuando el iPhone vuelve a estar alcanzable.
3. **Mostrar** "N dictado(s) pendiente(s)" en el inicio del reloj.
4. Si la sesión no está activada al terminar de grabar, **guardar** el dictado en vez de descartarlo.
5. **Diagnóstico del hoyo (no es el arreglo):** el reloj dice si no pudo leer lo que mandó el iPhone ("Actualiza la app del reloj") y muestra "actualizado hace X"; el iPhone deja de tragarse en silencio el error al mandar el contexto (lo registra en el log).

**Qué NO se toca:** cómo se interpreta, el hoyo por defecto de los dictados, reglas de golf, dinero, y que nada se anota sin Aceptar. **Cambiar cuál hoyo muestra el reloj queda fuera hasta confirmar la causa.**

**Cómo se prueba (pasa / no pasa)**
- Build iPhone y reloj ✅; todos los tests pasan.
- Pruebas del almacén: guardar, listar, quitar al entregarse, caducar a las 24 h, sobrevivir a una "reapertura" (nueva instancia sobre la misma carpeta).
- **No se puede probar en el reloj físico desde Xcode**: se prueba por TestFlight (dictar sin iPhone cerca, reabrir la app del reloj, acercar el iPhone y ver que el dictado llega).

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. Guardar el dictado | Sí. `PendingDictationStore` guarda una copia del audio en Application Support del reloj, con un índice JSON, hasta que el sistema confirma la entrega (`didFinish fileTransfer`). Se caduca a las 24 h | `WatchShared/WatchShared.swift`, `CaddieWatch Watch App/WatchModel.swift` | 6 pruebas nuevas ✅ (guardar y copiar, sobrevivir a reabrir, quitar al entregarse, caducar, ligar el envío con su entrada, índice sin archivo). **Solo el almacén está probado; el flujo con el reloj real no** |
| 2. Ya no se cancela al abrir | Sí. Se quitó `outstandingFileTransfers.forEach { $0.cancel() }` del `init`. Ahora `reconcileTransfers()` (al activarse la sesión) caduca lo viejo, cancela solo los envíos que no corresponden a ningún dictado guardado y reenvía los pendientes sin envío en curso | `WatchModel.swift` | Build reloj ✅; sin prueba automática (usa `WCSession`) |
| 3. Reenviar al volver el iPhone | Sí, `resendPending()` al cambiar a alcanzable | `WatchModel.swift` | Build ✅; sin prueba en el reloj real |
| 4. Mostrar pendientes | Sí: "N dictado(s) pendiente(s): se manda(n) cuando haya iPhone" en el inicio del reloj | `CaddieWatch Watch App/ContentView.swift` | Build ✅; no la vi en pantalla |
| 5. Sesión sin activar | Sí: el dictado se guarda en vez de descartarse ("Guardado. Se manda cuando haya conexión con el iPhone") | `WatchModel.swift` | Build ✅ |
| 6. Diagnóstico del hoyo | Sí, **no es el arreglo**: el reloj dice "No pude leer el hoyo del iPhone. Actualiza la app del reloj" si el contexto no se puede leer, y "Hoyo recibido hace X" cuando sí; el iPhone registra en el log el error al mandar el contexto en vez de tragárselo | `WatchModel.swift`, `ContentView.swift`, `V2/WatchBridgeV2.swift` | Build ✅ |

Build iPhone ✅ · Build reloj ✅ · Tests **324 de 324** ✅ (318 + 6 nuevos). El primer build tras crear el archivo de pruebas falló por orden de compilación y se repitió.
**El problema del hoyo inicial NO está arreglado:** no se confirmó la causa (Daniel no contestó si el iPhone está en el hoyo correcto ni si avanza con "Hoyo N listo →"). Solo se agregó el diagnóstico de arriba. Cambiar qué hoyo muestra el reloj queda para otro cambio.
No pude verificar: nada en el reloj físico (Xcode no lo ve); qué hace el iPhone si recibe el audio dormido (procesarlo llama a OpenAI por red y iOS puede suspender la app antes de terminar); ni que el sistema entregue `didFinish` en todos los casos.
Nota de proceso: el hook de Bash falló varias veces en esta tarea; la rama `cambio/2026-12-06-reloj-dictado-pendiente` puede no estar creada todavía.

**Integración y TestFlight (11-dic):** integrado en `main` (commit separado por cambio, merge `46a2bd5`), subido a GitHub y a TestFlight 1.0.3 ("Upload succeeded", archivo con el número de build 3; Xcode lo sube con el siguiente al exportar: confirmarlo en App Store Connect). Etiqueta `testflight-1.0.3-2026-12-11` en `8e37b84`. Las ramas se hicieron una por cambio y se integraron en un solo merge porque el primer intento de cambiar de rama falló con archivos a medias.

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 6-dic-2026 — Reporta que sin iPhone accesible el reloj no guarda el dictado y que al abrir deja el hoyo inicial. Aprueba "arréglalo". No contestó las dos preguntas de diagnóstico del hoyo (¿el iPhone está en el hoyo correcto? ¿avanza con "Hoyo N listo →"?).
