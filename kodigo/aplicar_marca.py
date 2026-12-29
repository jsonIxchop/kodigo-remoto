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
FUENTE = "https://github.com/jsonIxchop/kodigo-remoto"

RAIZ = Path(__file__).resolve().parent.parent
AQUI = Path(__file__).resolve().parent


def cambiar(archivo, *pares):
    ruta = RAIZ / archivo
    texto = ruta.read_bytes().decode("utf-8")
    for viejo, nuevo, veces in pares:
        n = texto.count(viejo)
        if n != veces:
            raise SystemExit(f"{archivo}: esperaba {veces} de {viejo!r}, hay {n}")
        texto = texto.replace(viejo, nuevo)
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
)
for toml in ("Cargo.toml", "libs/portable/Cargo.toml"):
    cambiar(
        toml,
        ('ProductName = "RustDesk"', f'ProductName = "{NOMBRE}"', 1),
        ('FileDescription = "RustDesk Remote Desktop"', f'FileDescription = "{NOMBRE}"', 1),
    )
cambiar("flutter/lib/desktop/widgets/tabbar_widget.dart", ('"RustDesk",', f'"{NOMBRE}",', 1))
# Acerca de: creditos originales intactos + aviso de version modificada con enlace al codigo.
cambiar(
    "flutter/lib/desktop/pages/desktop_setting_page.dart",
    (
        "              Container(\n                decoration: const BoxDecoration(color: Color(0xFF2c8cff)),",
        "              InkWell(\n                  onTap: () {\n"
        f"                    launchUrlString('{FUENTE}');\n"
        "                  },\n                  child: Text(\n"
        f"                    '{NOMBRE}: versión modificada de RustDesk (AGPL-3.0). Código fuente',\n"
        "                    style: linkStyle,\n                  ).marginSymmetric(vertical: 4.0)),\n"
        "              Container(\n                decoration: const BoxDecoration(color: Color(0xFF1B3054)),",
        1,
    ),
)

for origen, destinos in {
    "icon.ico": ["res/icon.ico", "res/tray-icon.ico", "flutter/windows/runner/resources/app_icon.ico", "flutter/assets/icon.ico"],
    "icon.png": ["res/icon.png", "flutter/assets/icon.png"],
    "logo_light.png": ["flutter/assets/logo_light.png"],
    "logo_dark.png": ["flutter/assets/logo_dark.png"],
}.items():
    for d in destinos:
        shutil.copyfile(AQUI / origen, RAIZ / d)
        print("ok", d)
