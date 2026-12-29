// Interfaz de inicio de KODIGO REMOTO (solo dibujo; la logica esta en kodigo_inicio.dart).
// Parte de una version modificada de RustDesk, licencia AGPL-3.0.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:qr_flutter/qr_flutter.dart';

const kAzul = Color(0xFF1B3054);
const kAzulClaro = Color(0xFF2D4674);
const kDorado = Color(0xFFFDC307);
const kGrisAzul = Color(0xFFEEF2F8);
const kTextoSuave = Color(0xFF465370);
const kRojo = Color(0xFFB3261E);
const kVerde = Color(0xFF1E8A5F);
const _linea = Color(0xFFD6DCE9);
const _fuente = 'Sora';

const kCompacto = 560.0;
const kAltoVentana = 38.0;

enum KodigoVista { inicio, ayuda, ajustes, seccion }

/// Texto y color del estado de conexion.
(String, Color) kodigoEstado(
    {required bool detenido,
    required bool internet,
    required bool listo,
    required bool conectando}) {
  if (detenido) return ('Servicio detenido', kRojo);
  if (!internet) return ('Sin internet', kRojo);
  if (listo) return ('Listo', kVerde);
  if (conectando) return ('Conectando…', kDorado);
  return ('Sin servidor', kRojo);
}

/// Fila de Ajustes que abre una seccion.
class KodigoSeccion {
  final String titulo;
  final VoidCallback onTap;
  const KodigoSeccion(this.titulo, this.onTap);
}

/// Letra, colores y controles de Kodigo para las pantallas de RustDesk.
ThemeData kodigoTema(ThemeData base) {
  Color relleno(Set<WidgetState> e, Color libre) =>
      e.contains(WidgetState.disabled)
          ? const Color(0xFFB4BDCF)
          : e.contains(WidgetState.selected)
              ? kAzul
              : libre;
  final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  const densidad = VisualDensity(horizontal: -4, vertical: -2);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    canvasColor: Colors.white,
    dividerColor: _linea,
    dividerTheme: const DividerThemeData(color: _linea),
    colorScheme: base.colorScheme.copyWith(
        primary: kAzul, secondary: kAzul, background: Colors.white),
    textTheme: base.textTheme
        .apply(fontFamily: _fuente, bodyColor: kAzul, displayColor: kAzul),
    iconTheme: const IconThemeData(color: kAzul),
    cardTheme: const CardTheme(
        color: Colors.transparent, elevation: 0, margin: EdgeInsets.zero),
    checkboxTheme: base.checkboxTheme.copyWith(
      visualDensity: densidad,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      fillColor: WidgetStateProperty.resolveWith((e) =>
          e.contains(WidgetState.selected)
              ? relleno(e, kAzul)
              : Colors.transparent),
      side: const BorderSide(color: Color(0xFF8391AD), width: 2),
    ),
    radioTheme: base.radioTheme.copyWith(
      visualDensity: densidad,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      fillColor: WidgetStateProperty.resolveWith(
          (e) => relleno(e, const Color(0xFF8391AD))),
    ),
    switchTheme: base.switchTheme.copyWith(
      thumbColor: WidgetStateProperty.resolveWith((e) =>
          e.contains(WidgetState.selected) ? relleno(e, kAzul) : Colors.white),
      trackColor: WidgetStateProperty.resolveWith((e) =>
          e.contains(WidgetState.selected)
              ? kDorado
              : const Color(0xFF8391AD)),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kAzul,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(64, 42),
        textStyle: _t(14, peso: FontWeight.w600),
        shape: forma,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: kAzul,
        side: const BorderSide(color: kAzul, width: 2),
        minimumSize: const Size(64, 42),
        textStyle: _t(14, peso: FontWeight.w600),
        shape: forma,
      ),
    ),
    inputDecorationTheme:
        base.inputDecorationTheme.copyWith(fillColor: kGrisAzul),
  );
}

/// Bloque de una seccion: titulo, contenido y linea, igual que las filas de Ajustes.
class KodigoBloque extends StatelessWidget {
  final String titulo;
  final List<Widget> extra;
  final List<Widget> children;
  const KodigoBloque(
      {super.key,
      required this.titulo,
      this.extra = const [],
      required this.children});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration:
            const BoxDecoration(border: Border(bottom: BorderSide(color: _linea))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(
                  child: Text(titulo,
                      style: _t(17, peso: FontWeight.w600, alto: 1.4))),
              ...extra,
            ]),
            const SizedBox(height: 4),
            for (final c in children)
              Padding(padding: const EdgeInsets.only(top: 4), child: c),
          ],
        ),
      );
}

/// Acerca de, en ingles. Conserva los avisos que pide la licencia AGPL-3.0.
class KodigoAcerca extends StatelessWidget {
  final String version;
  final String fecha;
  final String huella;
  final String id;

  /// Texto adicional de licencia que entrega el programa (normalmente vacio).
  final String licencia;
  final int anio;
  final VoidCallback onFuente;
  final VoidCallback onLicencia;
  final VoidCallback onPrivacidad;
  final VoidCallback onSitio;
  const KodigoAcerca(
      {super.key,
      required this.version,
      required this.fecha,
      required this.huella,
      required this.id,
      this.licencia = '',
      required this.anio,
      required this.onFuente,
      required this.onLicencia,
      required this.onPrivacidad,
      required this.onSitio});

  @override
  Widget build(BuildContext context) => SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KodigoBloque(titulo: 'KODIGO REMOTO', children: [
              _texto('KODIGO | Innovation & Development'),
              _texto('Version $version  ·  Build $fecha'),
              _texto('ID $id'),
              _texto('Fingerprint $huella'),
            ]),
            KodigoBloque(titulo: 'License', children: [
              _texto('Modified by Kodigo, December 2026. '
                  'Modifications © 2026 Kodigo.'),
              _texto('Based on RustDesk. '
                  'Copyright © $anio Purslane Tech Pte. Ltd.'),
              if (licencia.isNotEmpty) _texto(licencia),
              _texto('Free software under the GNU AGPL v3.0: you may '
                  'redistribute and modify it under that license. '
                  'It comes with ABSOLUTELY NO WARRANTY.'),
              const SizedBox(height: 4),
              Wrap(spacing: 10, runSpacing: 10, children: [
                _enlace('Source code', onFuente),
                _enlace('License', onLicencia),
                _enlace('Privacy', onPrivacidad),
                _enlace('Website', onSitio),
              ]),
            ]),
          ],
        ),
      );

  Widget _texto(String s) =>
      Text(s, style: _t(14, color: kTextoSuave, alto: 1.4));

  Widget _enlace(String s, VoidCallback onTap) => _Boton(
        onTap: onTap,
        fondo: kGrisAzul,
        radio: 10,
        alto: 40,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(s, style: _t(14, peso: FontWeight.w600)),
        ),
      );
}

class KodigoReciente {
  final String id;
  final String nombre;
  const KodigoReciente(this.id, this.nombre);
}

class KodigoIcono extends StatelessWidget {
  final String trazo;
  final double tam;
  final double grosor;
  final Color color;
  const KodigoIcono(this.trazo,
      {super.key, this.tam = 24, this.grosor = 1.75, this.color = kAzul});

  static const equipo =
      '<rect x="3" y="4" width="18" height="12" rx="1.5"/><path d="M12 16v4M8 20h8"/>';
  static const conectar =
      '<rect x="3" y="4" width="18" height="12" rx="1.5"/><path d="M12 16v4M8 20h8M8.5 10h7M13 7.5l2.5 2.5-2.5 2.5"/>';
  static const llave =
      '<circle cx="8" cy="15" r="4"/><path d="M11 12l8-8M16 7l3 3"/>';
  static const copiar =
      '<rect x="9" y="9" width="11" height="11" rx="2"/><path d="M5 15V5a1 1 0 0 1 1-1h9"/>';
  static const girar = '<path d="M20 11a8 8 0 1 0-2 6M20 5v6h-6"/>';
  static const ayuda =
      '<path d="M4 14v-2a8 8 0 0 1 16 0v2"/><rect x="3" y="13" width="4" height="6" rx="1.5"/><rect x="17" y="13" width="4" height="6" rx="1.5"/><path d="M19 19c0 1.7-2 2.5-5 2.5"/>';
  static const carpeta = '<path d="M3 6h6l2 2h10v11H3z"/>';
  static const tienda =
      '<path d="M6 8h12l1 12H5zM9 8a3 3 0 0 1 6 0"/>';
  static const ajustes =
      '<path d="M4 7h10M18 7h2M4 17h2M10 17h10"/><circle cx="16" cy="7" r="2"/><circle cx="8" cy="17" r="2"/>';
  static const volver = '<path d="M20 12H4M11 5l-7 7 7 7"/>';
  static const siguiente = '<path d="M9 5l7 7-7 7"/>';

  @override
  Widget build(BuildContext context) {
    final hex = (color.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#$hex" stroke-width="$grosor" stroke-linecap="round" stroke-linejoin="round">$trazo</svg>',
      width: tam,
      height: tam,
      excludeFromSemantics: true,
    );
  }
}

TextStyle _t(double tam,
        {FontWeight peso = FontWeight.w400, Color color = kAzul, double? alto}) =>
    TextStyle(
        fontFamily: _fuente,
        fontSize: tam,
        fontWeight: peso,
        color: color,
        height: alto,
        letterSpacing: 0,
        decoration: TextDecoration.none);

/// Boton plano con esquinas redondeadas.
class _Boton extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;
  final Color fondo;
  final BorderSide borde;
  final double radio;
  final double? ancho;
  final double? alto;
  final String? pista;
  final GestureTapDownCallback? onClicDerecho;
  const _Boton(
      {required this.onTap,
      required this.child,
      this.fondo = Colors.transparent,
      this.borde = BorderSide.none,
      this.radio = 14,
      this.ancho,
      this.alto,
      this.pista,
      this.onClicDerecho});

  @override
  Widget build(BuildContext context) {
    final forma = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radio), side: borde);
    final boton = SizedBox(
      width: ancho,
      height: alto,
      child: Material(
        color: fondo,
        shape: forma,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onSecondaryTapDown: onClicDerecho,
          customBorder: forma,
          child: Center(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );
    return pista == null ? boton : Tooltip(message: pista!, child: boton);
  }
}

/// Botones de la ventana (minimizar, maximizar, cerrar) sobre el contenido, sin barra gris.
class KodigoBotonesVentana extends StatelessWidget {
  final bool maximizada;
  final VoidCallback onMinimizar;
  final VoidCallback onMaximizar;
  final VoidCallback onCerrar;
  const KodigoBotonesVentana(
      {super.key,
      required this.maximizada,
      required this.onMinimizar,
      required this.onMaximizar,
      required this.onCerrar});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 6, 8, 0),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _BotonVentana('Minimizar', '<path d="M7 12h10"/>', onMinimizar),
          const SizedBox(width: 2),
          _BotonVentana(
              maximizada ? 'Restaurar' : 'Maximizar',
              maximizada
                  ? '<rect x="7" y="9" width="8" height="8" rx="2"/><path d="M10 7h5a2 2 0 0 1 2 2v5"/>'
                  : '<rect x="7" y="7" width="10" height="10" rx="2"/>',
              onMaximizar),
          const SizedBox(width: 2),
          _BotonVentana('Cerrar', '<path d="M7.5 7.5l9 9M16.5 7.5l-9 9"/>',
              onCerrar,
              cerrar: true),
        ]),
      );
}

class _BotonVentana extends StatefulWidget {
  final String pista;
  final String trazo;
  final VoidCallback onTap;
  final bool cerrar;
  const _BotonVentana(this.pista, this.trazo, this.onTap,
      {this.cerrar = false});

  @override
  State<_BotonVentana> createState() => _BotonVentanaState();
}

class _BotonVentanaState extends State<_BotonVentana> {
  var _encima = false;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: widget.pista,
        waitDuration: const Duration(seconds: 1),
        child: MouseRegion(
          onEnter: (_) => setState(() => _encima = true),
          onExit: (_) => setState(() => _encima = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 40,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: !_encima
                    ? Colors.transparent
                    : widget.cerrar
                        ? const Color(0xFFD13438)
                        : const Color(0xFFE3E9F3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: KodigoIcono(widget.trazo,
                  tam: 22,
                  grosor: 1.6,
                  color: _encima && widget.cerrar ? Colors.white : kAzul),
            ),
          ),
        ),
      );
}

class KodigoInicioVista extends StatelessWidget {
  final KodigoVista vista;
  final String miId;
  final bool copiado;

  /// null cuando no se usa contrasena de un solo uso.
  final String? clave;
  final TextEditingController idControl;
  final FocusNode? idFoco;
  final List<TextInputFormatter> idFormato;
  final bool faltaId;
  final List<KodigoReciente> recientes;
  final Color punto;
  final String estado;

  /// Accion pendiente junto al estado (Instalar, Actualizar, Iniciar).
  final String? accion;
  final VoidCallback? onAccion;
  final String aviso;
  final bool pedirPermiso;
  final bool puedeCambiarPermiso;
  final List<KodigoSeccion> secciones;
  final String tituloSeccion;
  final Widget? seccion;
  final String enlaceAyuda;

  final VoidCallback onCopiar;
  final VoidCallback onGirar;
  final VoidCallback onCopiarClave;
  final VoidCallback onAyuda;
  final VoidCallback onAbrirWhatsApp;
  final VoidCallback onVolver;
  final VoidCallback onConectar;
  final VoidCallback onArchivos;
  final ValueChanged<String> onEscribe;
  final ValueChanged<KodigoReciente> onReciente;
  final void Function(KodigoReciente, Offset)? onMenuReciente;
  final VoidCallback onTienda;
  final VoidCallback onAjustes;
  final ValueChanged<bool> onPedirPermiso;

  const KodigoInicioVista({
    super.key,
    required this.vista,
    required this.miId,
    required this.copiado,
    required this.clave,
    required this.idControl,
    this.idFoco,
    this.idFormato = const [],
    required this.faltaId,
    required this.recientes,
    required this.punto,
    required this.estado,
    this.accion,
    this.onAccion,
    this.aviso = '',
    required this.pedirPermiso,
    this.puedeCambiarPermiso = true,
    required this.secciones,
    this.tituloSeccion = '',
    this.seccion,
    required this.enlaceAyuda,
    required this.onCopiar,
    required this.onGirar,
    required this.onCopiarClave,
    required this.onAyuda,
    required this.onAbrirWhatsApp,
    required this.onVolver,
    required this.onConectar,
    required this.onArchivos,
    required this.onEscribe,
    required this.onReciente,
    this.onMenuReciente,
    required this.onTienda,
    required this.onAjustes,
    required this.onPedirPermiso,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 300, child: _panel()),
          Expanded(child: _derecha()),
        ],
      ),
    );
  }

  Widget _panel() {
    return Container(
      color: kAzul,
      // En ventanas bajas el panel se desplaza en vez de cortarse.
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 40, 28, 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset('assets/kodigo_panel.png',
                          width: 244,
                          fit: BoxFit.fitWidth,
                          filterQuality: FilterQuality.medium,
                          semanticLabel: 'KODIGO REMOTO'),
                      SizedBox(height: c.maxHeight < 520 ? 24 : 54),
                      _rotulo(KodigoIcono.equipo, 'ID'),
                      const SizedBox(height: 4),
                      _dato(copiado ? 'Copiado' : miId, 28,
                          KodigoIcono.copiar, 'Copiar ID', onCopiar, onCopiar),
                      if (clave != null) ...[
                        const SizedBox(height: 22),
                        _rotulo(KodigoIcono.llave, 'Contraseña'),
                        const SizedBox(height: 4),
                        _dato(clave!, 22, KodigoIcono.girar,
                            'Cambiar contraseña', onGirar, onCopiarClave),
                      ],
                      const SizedBox(height: 20),
                    ],
                  ),
                  if (vista == KodigoVista.inicio) _botonAyuda(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rotulo(String icono, String texto) => Row(children: [
        KodigoIcono(icono, tam: 20, color: const Color(0xFFD4DCEE)),
        const SizedBox(width: 10),
        Text(texto, style: _t(15, color: const Color(0xFFD4DCEE), alto: 1.6)),
      ]);

  Widget _dato(String valor, double tam, String icono, String pista,
          VoidCallback accion, VoidCallback alTocar) =>
      SizedBox(
        height: 44,
        child: Row(children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: alTocar,
                child: Text(valor,
                    maxLines: 1,
                    style: _t(tam, peso: FontWeight.w600, color: Colors.white)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _Boton(
              onTap: accion,
              pista: pista,
              ancho: 44,
              alto: 44,
              radio: 10,
              fondo: kAzulClaro,
              child: KodigoIcono(icono, tam: 20, color: Colors.white)),
        ]),
      );

  Widget _botonAyuda() => _Boton(
        onTap: onAyuda,
        fondo: kDorado,
        ancho: 244,
        alto: 80,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const KodigoIcono(KodigoIcono.ayuda, tam: 30, grosor: 2),
          const SizedBox(width: 14),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ayuda', style: _t(21, peso: FontWeight.w600, alto: 1.28)),
              Text('por WhatsApp',
                  style: _t(15, peso: FontWeight.w600, alto: 1.33)),
            ],
          ),
        ]),
      );

  Widget _derecha() {
    return LayoutBuilder(builder: (context, c) {
      final compacto = c.maxWidth < kCompacto;
      final lado = compacto ? 24.0 : 40.0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(lado, 52, lado, 0),
              child: switch (vista) {
                KodigoVista.inicio => _inicio(compacto),
                KodigoVista.ayuda => _ayuda(),
                KodigoVista.ajustes => _ajustes(),
                KodigoVista.seccion => _seccion(),
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: lado),
            child: SizedBox(height: 60, child: _pie(compacto)),
          ),
        ],
      );
    });
  }

  Widget _inicio(bool compacto) {
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: faltaId ? kRojo : kAzul, width: 2),
    );
    final tamId = compacto ? 21.0 : 26.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 68,
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: idControl,
                focusNode: idFoco,
                inputFormatters: idFormato,
                onChanged: onEscribe,
                onSubmitted: (_) => onConectar(),
                autocorrect: false,
                enableSuggestions: false,
                expands: true,
                maxLines: null,
                minLines: null,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.go,
                textAlignVertical: TextAlignVertical.center,
                cursorColor: kAzul,
                style: _t(tamId, peso: FontWeight.w600),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                  hoverColor: Colors.white,
                  hintText: faltaId ? 'Escribe el ID' : 'ID',
                  hintStyle: _t(tamId,
                      peso: FontWeight.w600, color: const Color(0xFF5B6880)),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: compacto ? 14 : 22),
                  border: borde,
                  enabledBorder: borde,
                  focusedBorder: borde.copyWith(
                      borderSide: BorderSide(
                          color: faltaId ? kRojo : const Color(0xFF2F65BA),
                          width: 3)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _Boton(
              onTap: onConectar,
              pista: compacto ? 'Conectar' : null,
              fondo: kAzul,
              alto: 68,
              ancho: compacto ? 68 : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compacto ? 0 : 24),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const KodigoIcono(KodigoIcono.conectar,
                      tam: 28, grosor: 2, color: Colors.white),
                  if (!compacto) ...[
                    const SizedBox(width: 12),
                    Text('Conectar',
                        style:
                            _t(18, peso: FontWeight.w600, color: Colors.white)),
                  ],
                ]),
              ),
            ),
            const SizedBox(width: 12),
            _Boton(
              onTap: onArchivos,
              pista: 'Enviar archivos',
              fondo: Colors.white,
              borde: const BorderSide(color: kAzul, width: 2),
              alto: 68,
              ancho: compacto ? 68 : 92,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const KodigoIcono(KodigoIcono.carpeta, tam: 28, grosor: 2),
                if (!compacto) ...[
                  const SizedBox(height: 2),
                  Text('Archivos',
                      style: _t(14, peso: FontWeight.w600, alto: 1.28)),
                ],
              ]),
            ),
          ]),
        ),
        if (aviso.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(aviso,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _t(14, color: kRojo, alto: 1.4)),
          ),
        if (recientes.isNotEmpty) ...[
          SizedBox(height: aviso.isEmpty ? 44 : 20),
          Text('Recientes', style: _t(16, peso: FontWeight.w600)),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: compacto ? 2 : 3,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                mainAxisExtent: 150,
              ),
              itemCount: recientes.length,
              itemBuilder: (_, i) => _reciente(recientes[i]),
            ),
          ),
        ],
      ],
    );
  }

  Widget _reciente(KodigoReciente r) => _Boton(
        onTap: () => onReciente(r),
        onClicDerecho: onMenuReciente == null
            ? null
            : (d) => onMenuReciente!(r, d.globalPosition),
        pista: r.id,
        fondo: kGrisAzul,
        radio: 16,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const KodigoIcono(KodigoIcono.equipo, tam: 52, grosor: 1.5),
            const SizedBox(height: 14),
            Text(r.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _t(16, peso: FontWeight.w600)),
          ]),
        ),
      );

  Widget _ayuda() => Center(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            QrImageView(
              data: enlaceAyuda,
              size: 228,
              padding: const EdgeInsets.all(12),
              backgroundColor: Colors.white,
              eyeStyle:
                  const QrEyeStyle(eyeShape: QrEyeShape.square, color: kAzul),
              dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square, color: kAzul),
            ),
            const SizedBox(height: 14),
            Text('Escanea con tu celular',
                textAlign: TextAlign.center,
                style: _t(26, peso: FontWeight.w600, alto: 1.2)),
            const SizedBox(height: 24),
            Wrap(
                spacing: 14,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _Boton(
                    onTap: onAbrirWhatsApp,
                    fondo: kDorado,
                    alto: 60,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Text('Abrir aquí',
                          style: _t(18, peso: FontWeight.w600)),
                    ),
                  ),
                  _Boton(
                    onTap: onVolver,
                    fondo: Colors.white,
                    borde: const BorderSide(color: kAzul, width: 2),
                    alto: 60,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child:
                          Text('Volver', style: _t(18, peso: FontWeight.w600)),
                    ),
                  ),
                ]),
          ]),
        ),
      );

  Widget _ajustes() => SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _titulo('Ajustes'),
            const SizedBox(height: 8),
            _fila(
              'Pedir permiso siempre',
              'Nadie entra sin tocar Aceptar. Oculta la contraseña.',
              fin: Switch(
                value: pedirPermiso,
                onChanged: puedeCambiarPermiso ? onPedirPermiso : null,
                activeColor: kAzul,
                activeTrackColor: kDorado,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFF8391AD),
                trackOutlineColor:
                    const WidgetStatePropertyAll(Colors.transparent),
              ),
            ),
            for (final s in secciones)
              _fila(s.titulo, '',
                  onTap: s.onTap,
                  fin: const KodigoIcono(KodigoIcono.siguiente, tam: 20)),
          ],
        ),
      );

  Widget _titulo(String texto) => Row(children: [
        _Boton(
            onTap: onVolver,
            pista: 'Volver',
            ancho: 48,
            alto: 48,
            radio: 12,
            fondo: kGrisAzul,
            child: const KodigoIcono(KodigoIcono.volver)),
        const SizedBox(width: 14),
        Expanded(
          child: Text(texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(26, peso: FontWeight.w600)),
        ),
      ]);

  Widget _seccion() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _titulo(tituloSeccion),
          const SizedBox(height: 8),
          Expanded(child: seccion ?? const SizedBox.shrink()),
        ],
      );

  Widget _fila(String titulo, String detalle,
      {Widget? fin, VoidCallback? onTap}) {
    final contenido = Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: _linea))),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: _t(17, peso: FontWeight.w600, alto: 1.4)),
              if (detalle.isNotEmpty)
                Text(detalle, style: _t(14, color: kTextoSuave, alto: 1.4)),
            ],
          ),
        ),
        if (fin != null) ...[const SizedBox(width: 20), fin],
      ]),
    );
    return onTap == null ? contenido : InkWell(onTap: onTap, child: contenido);
  }

  Widget _pie(bool compacto) => Row(children: [
        Expanded(
            child: Row(children: [
        if (vista == KodigoVista.inicio) ...[
          Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(color: punto, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Flexible(
              // Si no cabe se achica; nunca se corta con puntos.
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(estado, maxLines: 1, style: _t(15)))),
          if (accion != null) ...[
            const SizedBox(width: 14),
            _Boton(
              onTap: onAccion,
              fondo: kDorado,
              radio: 10,
              alto: 36,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child:
                    Text(accion!, style: _t(14, peso: FontWeight.w600)),
              ),
            ),
          ],
        ],
        ])),
        _Boton(
          onTap: onTienda,
          pista: compacto && accion != null ? 'Tienda' : null,
          radio: 10,
          alto: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const KodigoIcono(KodigoIcono.tienda, tam: 22),
              if (!compacto || accion == null) ...[
                const SizedBox(width: 10),
                Text('Tienda', style: _t(15, peso: FontWeight.w600)),
              ],
            ]),
          ),
        ),
        if (vista == KodigoVista.inicio) ...[
          const SizedBox(width: 4),
          _Boton(
              onTap: onAjustes,
              pista: 'Ajustes',
              radio: 10,
              ancho: 44,
              alto: 44,
              child: const KodigoIcono(KodigoIcono.ajustes, tam: 22)),
        ],
      ]);
}
