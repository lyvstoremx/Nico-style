# DARK RESET · EXTERNAL V2

Patcher de Free Fire. La app es solo la interfaz y el motor de 3106: no trae
parches ni worker dentro, todo se conecta después.

- Key máster local: `DARKRESET10` (cámbiala)
- Bundle: com.lyvstoremx.darkreset
- Logo: `DarkReset/Assets.xcassets/Logo.imageset/logo.jpg`
- Ícono: `DarkReset/Assets.xcassets/AppIcon.appiconset/icon.jpg`

## Compilar

    brew install xcodegen
    xcodegen generate

O usa el workflow de Actions: cada push a `main` compila y deja el IPA como
artefacto. No requiere firma.

## Qué cambiar al continuar el proyecto

1. `DarkReset/Config.swift`:
   - `worker`: la URL de tu worker de Cloudflare.
   - `appSecret`: el secreto compartido con tu worker.
   - `masterKey`: cámbiala por la tuya. Va en el cliente, cualquiera que abra
     el IPA la ve.
   - `contact` y `discord`: tus enlaces. Si están vacíos, los botones se ocultan.
   - `version`: súbela en cada release.
2. Despliega tu worker y crea tus namespaces KV.
3. Sube tus `.3106` al KV con estos nombres, o ajusta `Screens.swift` a los tuyos:
   `aim_drag`, `aim_cuello`, `aim_head_antena`, `aim_pecho`,
   `aim_pecho_antena`, `aim_drag_antena`, `holo_neon`,
   `holo_neon_negro`, `holo_3d`, `holo_arcoiris`, `holo_rojo`,
   `textura_1`, `textura_2`, `textura_3`, `textura_4`, `textura_5`.
4. Cambia `PRODUCT_BUNDLE_IDENTIFIER` en `project.yml` si quieres otro
   identificador y así no chocar con la app original.
5. Sube `Config.version` y el `minVersion` del worker en cada release, para
   cortar las builds viejas.

## Arquitectura

- `Engine/Gate.swift` — valida la key y entrega el catálogo.
- `Engine/Packages.swift` — baja los `.3106` a la caché local.
- `Engine/Patcher.swift` — copia al juego, pone permisos y hace respring.
- `Engine/GamePath.swift` — localiza la instalación de Free Fire normal o max.

La UI nunca toca archivos ni red: solo llama `syncAndApply()`. Si un parche
falla, el resto continúa.

## Rutas de aplicación

`Patcher.apply` escribe en el bundle de Free Fire y en su `Documents`, con
permisos 644. Si tu hook lee desde otra ruta o con otro nombre de archivo,
ajústalo ahí.

## Modo visual

Con `Config.worker` vacío la app no hace red: cualquier key entra como `DEMO`
y el apply solo copia lo que ya esté en caché. Al llenar `worker` y
`appSecret` se enciende la validación real.
