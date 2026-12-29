#!/usr/bin/env python3
"""Convierte RustDesk 1.5.5 en KODIGO REMOTO.

KODIGO REMOTO es una version modificada de RustDesk (https://github.com/rustdesk/rustdesk),
(c) Purslane Tech Pte. Ltd., y se distribuye con la misma licencia AGPL-3.0 (ver LICENCE).
Este script es el registro completo de los cambios; se ejecuta en la raiz del repositorio
antes de compilar.
"""
import shutil
from pathlib import Path

NOMBRE = "KODIGO REMOTO"
INTERNO = "KODIGO-REMOTO"  # RustDesk solo admite letras, numeros, guion y guion bajo
SERVIDOR = "remoto.somoskodigo.com"
CLAVE_PUBLICA = "fdUhxMU8uJfCKZ1cVOeO9l3cKdwW+noHVnEidmCO5SY="
FUENTE = "https://github.com/jsonIxchop/kodigo-remoto/tree/kodigo"
LICENCIA = "https://github.com/jsonIxchop/kodigo-remoto/blob/kodigo/LICENCE"
SITIO = "https://somoskodigo.com"
PRIVACIDAD = "https://somoskodigo.com/politica-de-privacidad/"

RAIZ = Path(__file__).resolve().parent.parent
AQUI = Path(__file__).resolve().parent


def cambiar(archivo, *pares):
    ruta = RAIZ / archivo
    texto = ruta.read_bytes().decode("utf-8")
    crlf = "\r\n" in texto  # git en Windows convierte los saltos de linea
    texto = texto.replace("\r\n", "\n")
    for viejo, nuevo, veces in pares:
        n = texto.count(viejo)
        if n != veces:
            raise SystemExit(f"{archivo}: esperaba {veces} de {viejo!r}, hay {n}")
        texto = texto.replace(viejo, nuevo)
    if crlf:
        texto = texto.replace("\n", "\r\n")
    ruta.write_bytes(texto.encode("utf-8"))
    print("ok", archivo)


# Nombre, servidor y clave. Son valores predeterminados: se pueden cambiar en Ajustes > Red.
cambiar(
    "libs/hbb_common/src/config.rs",
    ('RwLock::new("RustDesk".to_owned())', f'RwLock::new("{INTERNO}".to_owned())', 1),
    (
        "pub static ref DEFAULT_SETTINGS: RwLock<HashMap<String, String>> = Default::default();",
        "pub static ref DEFAULT_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([\n"
        f'        ("custom-rendezvous-server".to_owned(), "{SERVIDOR}".to_owned()),\n'
        f'        ("relay-server".to_owned(), "{SERVIDOR}".to_owned()),\n'
        f'        ("key".to_owned(), "{CLAVE_PUBLICA}".to_owned()),\n'
        "    ]));",
        1,
    ),
    # Opcion propia de RustDesk para ocultar "Con tecnologia de RustDesk" en el inicio.
    (
        "pub static ref BUILTIN_SETTINGS: RwLock<HashMap<String, String>> = Default::default();",
        "pub static ref BUILTIN_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([\n"
        '        ("hide-powered-by-me".to_owned(), "Y".to_owned()),\n'
        "    ]));",
        1,
    ),
)
# Sin pestana de cuenta (la cuenta es del servicio de pago de RustDesk), en espanol y tema claro.
cambiar(
    "libs/hbb_common/src/config.rs",
    (
        "pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = Default::default();",
        "pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([\n"
        '        ("disable-account".to_owned(), "Y".to_owned()),\n'
        "    ]));",
        1,
    ),
    (
        "pub static ref DEFAULT_LOCAL_SETTINGS: RwLock<HashMap<String, String>> = Default::default();",
        "pub static ref DEFAULT_LOCAL_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([\n"
        '        ("lang".to_owned(), "es".to_owned()),\n'
        '        ("theme".to_owned(), "light".to_owned()),\n'
        "    ]));",
        1,
    ),
)
# En los textos se muestra con espacio.
cambiar(
    "src/lang.rs",
    ("let app_name = crate::get_app_name();", "let app_name = crate::get_app_name().replace('-', \" \");", 1),
)
cambiar("flutter/windows/runner/main.cpp", ('app_name = L"RustDesk";', f'app_name = L"{INTERNO}";', 1))
cambiar(
    "flutter/windows/runner/Runner.rc",
    ('"FileDescription", "RustDesk Remote Desktop"', f'"FileDescription", "{NOMBRE}"', 1),
    ('"ProductName", "RustDesk"', f'"ProductName", "{NOMBRE}"', 1),
    ('"CompanyName", "Purslane Tech Pte. Ltd."', '"CompanyName", "Kodigo"', 1),
    ('"InternalName", "rustdesk"', f'"InternalName", "{INTERNO}"', 1),
    ('"OriginalFilename", "rustdesk.exe"', f'"OriginalFilename", "{INTERNO}.exe"', 1),
)
for toml in ("Cargo.toml", "libs/portable/Cargo.toml"):
    cambiar(
        toml,
        ('ProductName = "RustDesk"', f'ProductName = "{NOMBRE}"', 1),
        ('FileDescription = "RustDesk Remote Desktop"', f'FileDescription = "{NOMBRE}"', 1),
        ('OriginalFilename = "rustdesk.exe"', f'OriginalFilename = "{INTERNO}.exe"', 1),
    )
cambiar(
    "flutter/lib/desktop/widgets/tabbar_widget.dart",
    ('"RustDesk",', f'"{NOMBRE}",', 1),
    (
        "import 'package:flutter_hbb/consts.dart';",
        "import 'package:flutter_hbb/consts.dart';\nimport 'package:flutter_hbb/desktop/pages/kodigo_ui.dart';",
        1,
    ),
    # Ventana principal sin barra gris: el contenido llega hasta arriba y los botones flotan encima.
    (
        "  @override\n  Widget build(BuildContext context) {\n    return Column(children: [\n      Obx(() {\n",
        '''  Widget _barraKodigo() => Material(
        type: MaterialType.transparency,
        child: SizedBox(
          height: kAltoVentana,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  final ahora = DateTime.now().millisecondsSinceEpoch;
                  final pasado = ahora - _lastClickTime;
                  _lastClickTime = ahora;
                  if (pasado < bind.getDoubleClickTime()) {
                    toggleMaximize(true)
                        .then((v) => stateGlobal.setMaximized(v));
                  }
                },
                onPanStart: (_) => startDragging(true),
                child: const SizedBox.expand(),
              ),
            ),
            Obx(() => KodigoBotonesVentana(
                  maximizada: stateGlobal.isMaximized.value,
                  onMinimizar: () => windowManager.minimize(),
                  onMaximizar: () => toggleMaximize(true)
                      .then((v) => stateGlobal.setMaximized(v)),
                  onCerrar: () async {
                    if (await onWindowCloseButton?.call() ?? true) {
                      await windowManager.close();
                    }
                  },
                )),
          ]),
        ),
      );

  Widget _ventanaKodigo() {
    final pagina = _buildPageView();
    return Stack(children: [
      Positioned.fill(
        child: Obx(() => Padding(
              padding:
                  EdgeInsets.only(top: isHideSingleItem() ? 0 : _kTabBarHeight),
              child: pagina,
            )),
      ),
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: Obx(() => isHideSingleItem()
            ? _barraKodigo()
            : SizedBox(height: _kTabBarHeight, child: _buildBar())),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (tabType == DesktopTabType.main &&
        isWindows &&
        !kUseCompatibleUiMode &&
        !bind.isIncomingOnly()) {
      return _ventanaKodigo();
    }
    return Column(children: [
      Obx(() {
''',
        1,
    ),
)
SECCIONES = "flutter/lib/desktop/pages/desktop_setting_page.dart"


def cambiar_tramo(archivo, inicio, fin, nuevo):
    """Cambia desde `inicio` hasta justo antes de `fin`; los dos deben ser unicos."""
    texto = (RAIZ / archivo).read_bytes().decode("utf-8").replace("\r\n", "\n")
    for marca in (inicio, fin):
        if texto.count(marca) != 1:
            raise SystemExit(f"{archivo}: esperaba 1 de {marca!r}, hay {texto.count(marca)}")
    tramo = texto[texto.index(inicio):texto.index(fin)]
    if not tramo:
        raise SystemExit(f"{archivo}: tramo vacio en {inicio!r}")
    cambiar(archivo, (tramo, nuevo, 1))


# Acerca de, en ingles: se conserva el copyright original (AGPL) y se enlazan codigo y licencia.
cambiar_tramo(
    SECCIONES,
    "      const linkStyle = TextStyle(decoration: TextDecoration.underline);\n",
    "//#endregion\n\n//#region components\n",
    f"""      return SingleChildScrollView(
        child: KodigoAcerca(
          version: version,
          fecha: buildDate,
          huella: fingerprint,
          id: myId,
          licencia: license,
          anio: DateTime.now().year,
          onFuente: () => launchUrlString('{FUENTE}'),
          onLicencia: () => launchUrlString('{LICENCIA}'),
          onPrivacidad: () => launchUrlString('{PRIVACIDAD}'),
          onSitio: () => launchUrlString('{SITIO}'),
        ),
      );
    }});
  }}
}}

""",
)
# Las secciones de Ajustes se abren dentro de la pantalla de inicio: sin menu lateral ni tarjetas grises.
cambiar_tramo(
    SECCIONES,
    "Widget _Card(\n",
    "// ignore: non_constant_identifier_names\nWidget _OptionCheckBox(\n",
    """Widget _Card(
    {required String title,
    required List<Widget> children,
    List<Widget>? title_suffix}) {
  return KodigoBloque(
    titulo: translate(title),
    extra: title_suffix ?? const [],
    children: children,
  );
}

""",
)
cambiar(
    SECCIONES,
    (
        "import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';",
        "import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';\n"
        "import 'package:flutter_hbb/desktop/pages/kodigo_ui.dart';",
        1,
    ),
    ("          SizedBox(\n            width: _kTabWidth,", "          if (isWeb) SizedBox(\n            width: _kTabWidth,", 1),
    ("          const VerticalDivider(width: 1),", "          if (isWeb) const VerticalDivider(width: 1),", 1),
    ("const double _kCardLeftMargin = 15;", "const double _kCardLeftMargin = 0;", 1),
    ("const double _kContentHMargin = 15;", "const double _kContentHMargin = 0;", 1),
    ("const double _kCheckBoxLeftMargin = 10;", "const double _kCheckBoxLeftMargin = 0;", 1),
    ("const double _kRadioLeftMargin = 10;", "const double _kRadioLeftMargin = 0;", 1),
    ("contentPadding: EdgeInsets.symmetric(horizontal: 16),", "contentPadding: EdgeInsets.zero,", 1),
    ("const Divider(height: 1, indent: 16, endIndent: 16)", "const Divider(height: 1)", 1),
    # Etiquetas largas: bajan de linea en vez de salirse.
    (
        "      Text(\n        '${translate(label)}: ',\n"
        "        style: TextStyle(color: disabledTextColor(context, enabled)),\n      ),",
        "      Flexible(\n          child: Text(\n        '${translate(label)}: ',\n"
        "        style: TextStyle(color: disabledTextColor(context, enabled)),\n      )),",
        1,
    ),
)
# Las listas desplegables toman la letra del tema.
cambiar(
    "flutter/lib/common.dart",
    (
        "            style: TextStyle(\n                color: enabled\n"
        "                    ? Theme.of(context).textTheme.titleMedium?.color",
        "            style: TextStyle(\n"
        "                fontFamily: Theme.of(context).textTheme.titleMedium?.fontFamily,\n"
        "                color: enabled\n"
        "                    ? Theme.of(context).textTheme.titleMedium?.color",
        1,
    ),
)
# La ventana principal, sus cuadros y el instalador usan la letra y los colores de Kodigo.
cambiar(
    "flutter/lib/main.dart",
    (
        "import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';",
        "import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';\n"
        "import 'package:flutter_hbb/desktop/pages/kodigo_ui.dart';",
        1,
    ),
    (
        "          theme: MyTheme.lightTheme,\n",
        "          theme: isDesktop\n              ? kodigoTema(MyTheme.lightTheme)\n              : MyTheme.lightTheme,\n",
        1,
    ),
    (
        "const InstallPage(), ",
        "Theme(data: kodigoTema(MyTheme.lightTheme), child: const InstallPage()), ",
        1,
    ),
)
cambiar("flutter/lib/desktop/pages/install_page.dart", ("https://rustdesk.com/privacy.html", LICENCIA, 2))
cambiar("flutter/lib/desktop/pages/connection_page.dart", ("https://rustdesk.com/pricing", SITIO, 1))
cambiar("flutter/lib/common.dart", ("Uri.parse('https://rustdesk.com')", f"Uri.parse('{SITIO}')", 1))

# Cuadros de aviso del inicio: azul y dorado en vez de rosado.
cambiar(
    "flutter/lib/desktop/pages/desktop_home_page.dart",
    ("Color.fromARGB(255, 226, 66, 188)", "Color.fromARGB(255, 27, 48, 84)", 1),
    ("Color.fromARGB(255, 244, 114, 124)", "Color.fromARGB(255, 46, 84, 146)", 1),
)
# Pantalla de inicio propia: flutter/lib/desktop/pages/kodigo_inicio.dart y kodigo_ui.dart.
cambiar(
    "flutter/lib/desktop/pages/desktop_home_page.dart",
    (
        "import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';",
        "import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';\n"
        "import 'package:flutter_hbb/desktop/pages/kodigo_inicio.dart';",
        1,
    ),
    (
        "    final isIncomingOnly = bind.isIncomingOnly();\n    return _buildBlock(\n        child: Row(",
        "    final isIncomingOnly = bind.isIncomingOnly();\n"
        "    if (!isIncomingOnly && !bind.isOutgoingOnly()) {\n"
        "      return _buildBlock(\n"
        "          child: KodigoInicio(error: systemError, servicioDetenido: svcStopped));\n"
        "    }\n"
        "    return _buildBlock(\n        child: Row(",
        1,
    ),
)
cambiar(
    "flutter/lib/desktop/pages/desktop_tab_page.dart",
    (
        "              controller: tabController,\n              tail: Offstage(\n"
        "                offstage: bind.isIncomingOnly() || bind.isDisableSettings(),",
        "              controller: tabController,\n              showLogo: false,\n              tail: Offstage(\n"
        "                offstage: true, // Ajustes se abre desde la pantalla de inicio",
        1,
    ),
)
cambiar("flutter/windows/runner/main.cpp", ("Win32Window::Size size(800u, 600u);", "Win32Window::Size size(960u, 620u);", 1))
# Azul de Kodigo en botones, interruptores y menus.
cambiar(
    "flutter/lib/common.dart",
    ("accent = Color(0xFF0071FF)", "accent = Color(0xFF2F65BA)", 1),
    ("accent50 = Color(0x770071FF)", "accent50 = Color(0x772F65BA)", 1),
    ("accent80 = Color(0xAA0071FF)", "accent80 = Color(0xAA2F65BA)", 1),
    ("button = Color(0xFF2C8CFF)", "button = Color(0xFF1B3054)", 1),
)
cambiar(
    "flutter/pubspec.yaml",
    (
        "  fonts:\n    - family: GestureIcons\n",
        "  fonts:\n    - family: Sora\n      fonts:\n"
        "        - asset: assets/sora_400.ttf\n"
        "        - asset: assets/sora_600.ttf\n          weight: 600\n"
        "    - family: GestureIcons\n",
        1,
    ),
)
# Icono de la ventana al tamano exacto de la barra de tareas (24 px al 100%), para que no salga borroso.
cambiar(
    "flutter/windows/runner/win32_window.cpp",
    (
        "  g_custom_icon_ = (HICON)LoadImageW(\n      nullptr, icon_path.c_str(), IMAGE_ICON, 0, 0,\n"
        "      LR_LOADFROMFILE | LR_DEFAULTSIZE);",
        "  HDC screen = GetDC(nullptr);\n"
        "  int icon_size = MulDiv(24, GetDeviceCaps(screen, LOGPIXELSX), 96);\n"
        "  ReleaseDC(nullptr, screen);\n"
        "  g_custom_icon_ = (HICON)LoadImageW(\n      nullptr, icon_path.c_str(), IMAGE_ICON, icon_size, icon_size,\n"
        "      LR_LOADFROMFILE);",
        1,
    ),
)
# El acceso directo del escritorio se llama "KODIGO REMOTO", con espacio.
cambiar(
    "src/platform/windows.rs",
    (
        r'"copy /Y \"{}\\{}.lnk\" \"%PUBLIC%\\Desktop\\\"",',
        rf'"copy /Y \"{{}}\\{{}}.lnk\" \"%PUBLIC%\\Desktop\\{NOMBRE}.lnk\"\n'
        # Quita el acceso directo de versiones anteriores y refresca los iconos guardados por Windows.
        r'if exist \"%PUBLIC%\\Desktop\\KODIGO-REMOTO.lnk\" del /f /q \"%PUBLIC%\\Desktop\\KODIGO-REMOTO.lnk\"\n'
        r'start \"\" ie4uinit.exe -show\n",',
        1,
    ),
    (
        r'    if exist \"%PUBLIC%\\Desktop\\{app_name}.lnk\" del /f /q \"%PUBLIC%\\Desktop\\{app_name}.lnk\"' + "\n",
        r'    if exist \"%PUBLIC%\\Desktop\\{app_name}.lnk\" del /f /q \"%PUBLIC%\\Desktop\\{app_name}.lnk\"' + "\n"
        rf'    if exist \"%PUBLIC%\\Desktop\\{NOMBRE}.lnk\" del /f /q \"%PUBLIC%\\Desktop\\{NOMBRE}.lnk\"' + "\n",
        1,
    ),
)

for origen, destinos in {
    "icon.ico": ["res/icon.ico", "flutter/windows/runner/resources/app_icon.ico", "flutter/assets/icon.ico"],
    "tray-icon.ico": ["res/tray-icon.ico"],
    "icon.png": ["res/icon.png", "flutter/assets/icon.png"],
    "logo_light.png": ["flutter/assets/logo_light.png"],
    "logo_dark.png": ["flutter/assets/logo_dark.png"],
    "flutter/kodigo_panel.png": ["flutter/assets/kodigo_panel.png"],
    "flutter/sora_400.ttf": ["flutter/assets/sora_400.ttf"],
    "flutter/sora_600.ttf": ["flutter/assets/sora_600.ttf"],
    "flutter/sora_LICENSE.txt": ["flutter/assets/sora_LICENSE.txt"],
    "flutter/kodigo_ui.dart": ["flutter/lib/desktop/pages/kodigo_ui.dart"],
    "flutter/kodigo_inicio.dart": ["flutter/lib/desktop/pages/kodigo_inicio.dart"],
    "flutter/kodigo_ui_test.dart": ["flutter/test/kodigo_ui_test.dart"],
}.items():
    for d in destinos:
        shutil.copyfile(AQUI / origen, RAIZ / d)
        print("ok", d)
