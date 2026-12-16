<!-- translated-from: 2a61ce67e40d7748 -->
<!-- LANGUAGES:START -->
[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **Español** · [Français](README.fr.md) · [Deutsch](README.de.md)
<!-- LANGUAGES:END -->

# KeynoteWebpage — páginas web en vivo en diapositivas de Keynote

KeynoteWebpage es una pequeña app de la barra de menús de macOS que coloca páginas web en
vivo, en las que se puede hacer clic, en tus diapositivas de Keynote. Marcas un lugar de la
diapositiva con un marcador de posición etiquetado con una dirección web. Mientras se
reproduce la presentación, KeynoteWebpage muestra la página real justo en ese lugar, y
desaparece cuando pasas a otra diapositiva.

## Instalación

**Descarga:** abre `Release/KeynoteWebpage.dmg` y arrastra KeynoteWebpage a Aplicaciones.

**O compílala tú mismo.** Necesitas macOS 13 o posterior y Xcode o las Command Line Tools
(`xcode-select --install`):

```bash
git clone https://github.com/hungweitseng/KeynoteWebpagePlugin.git
cd KeynoteWebpagePlugin
./build.sh
open KeynoteWebpage.app
```

El icono de KeynoteWebpage, una pantalla con un globo terráqueo, aparece en la barra de
menús. Para trabajar con el código en Xcode, abre `Package.swift`.

**Permite que controle Keynote.** La primera vez que KeynoteWebpage se comunica con Keynote,
macOS pregunta si KeynoteWebpage puede controlar Keynote. Haz clic en **Aceptar**. Si se te
pasó, actívalo en Ajustes del Sistema → Privacidad y seguridad → Automatización →
KeynoteWebpage → Keynote.

## Poner una página web en una diapositiva

Usa cualquiera de estas opciones:

- **Menú:** elige *Insertar objeto web en la diapositiva actual…* en el menú de
  KeynoteWebpage y escribe una dirección. Se añade un recuadro etiquetado `web: <dirección>`.
  Muévelo y cambia su tamaño donde deba aparecer la página.
- **Figura o cuadro de texto:** crea uno cuyo texto empiece por `web:`, por ejemplo
  `web: https://www.ece.ucr.edu`. El `https://` es opcional.
- **Imagen:** usa una captura de la página como marcador, para que la diapositiva se vea
  bien incluso sin KeynoteWebpage. Pon `web: <dirección>` en la descripción de la imagen
  (Formato → Imagen → Descripción).
- **Notas del presentador:** una línea `web: <dirección>` llena **toda la diapositiva** con
  la página.

Una diapositiva puede contener varias páginas web.

### Fondo transparente

Añade la palabra `transparent` después de la dirección, como en
`web: https://example.com transparent`, o marca *Fondo transparente* en el cuadro de
inserción. Se elimina el fondo propio de la página para que se vea tu diapositiva. Las
partes que dibuja el propio sitio, como paneles y barras de herramientas, conservan sus
colores, así que cuánto se transparenta depende del sitio.

Un recuadro transparente insertado desde el menú se vuelve invisible (opacidad 0) para que
no se vea a través de la página. Para seleccionarlo después, haz clic donde está o pulsa ⌘A
en la diapositiva. Para volver a verlo, sube su opacidad en Formato → Estilo.

## Presentar

Reproduce la presentación como siempre, a pantalla completa o con Reproducir → En ventana.
En una diapositiva etiquetada, la página aparece sobre su marcador.

- **Ratón:** haz clic en enlaces, desplázate y rellena formularios directamente en la
  diapositiva. Keynote oculta el puntero al reproducir a pantalla completa, así que
  KeynoteWebpage dibuja su propio puntero sobre las páginas web. Para ver el puntero en
  todas las diapositivas, activa Keynote → Ajustes → Pase de diapositivas → "Mostrar el
  puntero al usar el ratón o el trackpad".
- **Mando de presentación, Re Pág, Av Pág y Esc** siempre controlan Keynote, incluso
  después de hacer clic dentro de una página.
- **Las flechas y la barra espaciadora** desplazan la página una vez que haces clic dentro.
  Usa el mando o Av Pág para avanzar.
- **Las páginas siguen cargadas** durante la sesión, así que al volver a una diapositiva la
  página aparece como la dejaste. *Volver a cargar las páginas* en el menú las reinicia.
- **Los inicios de sesión se recuerdan**, así que un sitio en el que inicies sesión una vez
  sigue con la sesión iniciada.
- **Varias pantallas:** KeynoteWebpage detecta qué pantalla muestra la presentación. Si se
  equivoca, elige la pantalla en *Pantalla de la presentación* en el menú.

## Idiomas

La app sigue el idioma de tu Mac: English, 繁體中文, 简体中文, 日本語, 한국어, Español,
Français y Deutsch. Para usarla en un idioma distinto al de tu Mac, elige uno para
KeynoteWebpage en Ajustes del Sistema → General → Idioma y región → Apps.

Este README y los textos de la app se traducen automáticamente. Cuando `README.md` o
`Localization/en.lproj` cambian en `main`, una GitHub Action
(`.github/workflows/translate.yml`) ejecuta `scripts/translate.py`, que usa la API de Claude
para actualizar solo lo que cambió, y confirma los resultados. Necesita un secreto del
repositorio llamado `ANTHROPIC_API_KEY`. También puedes ejecutarlo tú:

```bash
ANTHROPIC_API_KEY=... python3 scripts/translate.py
```

Para añadir un idioma, agrégalo a `LANGS` en `scripts/translate.py` y ejecuta el script con
`--force`. `build.sh` incluye en la app todas las carpetas de `Localization/`. Las
correcciones manuales a un texto traducido de la app se conservan hasta que cambie su texto
en inglés.

## Solución de problemas

- La primera línea del menú muestra lo que ve KeynoteWebpage: si se está reproduciendo una
  presentación y cuántas páginas web hay en la diapositiva actual.
- *Probar superposición* muestra una página de ejemplo en el centro de la pantalla durante
  5 segundos, para comprobar que KeynoteWebpage puede dibujar sobre otras apps.
- *Abrir registro* abre `~/Library/Logs/KeynoteWebpage.log`, que registra cada paso: la
  presentación, los marcadores encontrados, la ventana de la presentación y dónde se colocó
  cada página.

## Limitaciones conocidas

- Los marcadores dentro de un **grupo** no se detectan. Desagrúpalos.
- La **rotación** se ignora. La página es siempre un rectángulo derecho.
- Las **animaciones de composición** del marcador se ignoran. La página aparece en cuanto
  aparece la diapositiva.
- Con Reproducir → En ventana, la página puede desviarse unos puntos según la barra de
  título de la ventana.
- La página tapa todo lo que esté por encima del marcador en la diapositiva.

## Cómo funciona

`KeynoteBridge.swift` pregunta a Keynote mediante AppleScript, unas tres veces por segundo,
si se está reproduciendo una presentación y qué diapositiva se muestra. Cuando cambia la
diapositiva, lee su tamaño y cada figura, cuadro de texto, imagen y línea de notas del
presentador etiquetada con `web:`. `SlideLocator.swift` encuentra la ventana de la
presentación, encaja la diapositiva en ella como lo hace Keynote y convierte la posición de
cada marcador en coordenadas de pantalla. `WebPanel.swift` es una ventana WebKit sin bordes
que flota sobre la presentación sin tomar el foco, así que Keynote sigue respondiendo a tu
mando.
