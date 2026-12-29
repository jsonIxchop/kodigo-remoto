// Dibuja las pantallas de KODIGO REMOTO para revisarlas antes de compilar.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/desktop/pages/kodigo_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _recientes = [
  KodigoReciente('111 222 333', 'Ejemplo 1'),
  KodigoReciente('444 555 666', 'DESKTOP-9QK2L7M-LARGO'),
  KodigoReciente('777 888 999', 'Ejemplo 3'),
  KodigoReciente('777 888 000', 'Ejemplo 4'),
];

Widget _app(KodigoVista vista,
        {String? clave = 'k7m2xa',
        String id = '',
        bool falta = false,
        List<KodigoReciente> recientes = _recientes,
        String? accion,
        (String, Color) estado = ('Listo', kVerde),
        String titulo = '',
        Widget? seccion,
        void Function(String)? toque}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Stack(children: [
        Positioned.fill(
            child: KodigoInicioVista(
        vista: vista,
        miId: '1 841 575 754',
        copiado: false,
        clave: clave,
        idControl: TextEditingController(text: id),
        faltaId: falta,
        recientes: recientes,
        punto: estado.$2,
        estado: estado.$1,
        accion: accion,
        onAccion: () => toque?.call('accion'),
        pedirPermiso: clave == null,
        secciones: [
          for (final s in const [
            'General e idioma',
            'Contraseña y seguridad',
            'Red',
            'Pantalla',
            'Impresora',
            'Soporte por WhatsApp',
            'Acerca de'
          ])
            KodigoSeccion(s, () => toque?.call(s))
        ],
        tituloSeccion: titulo,
        seccion: seccion,
        enlaceAyuda: 'https://wa.me/50238460334?text=Hola',
        onCopiar: () => toque?.call('copiar'),
        onGirar: () => toque?.call('girar'),
        onCopiarClave: () => toque?.call('clave'),
        onAyuda: () => toque?.call('ayuda'),
        onAbrirWhatsApp: () => toque?.call('whatsapp'),
        onVolver: () => toque?.call('volver'),
        onConectar: () => toque?.call('conectar'),
        onArchivos: () => toque?.call('archivos'),
        onEscribe: (_) {},
        onReciente: (r) => toque?.call(r.id),
        onTienda: () => toque?.call('tienda'),
        onAjustes: () => toque?.call('ajustes'),
        onPedirPermiso: (_) => toque?.call('permiso'),
        )),
        Positioned(
          top: 0,
          right: 0,
          child: KodigoBotonesVentana(
            maximizada: false,
            onMinimizar: () => toque?.call('min'),
            onMaximizar: () => toque?.call('max'),
            onCerrar: () => toque?.call('cerrar'),
          ),
        ),
      ]),
    );

// Controles con el tema de Kodigo, como quedan dentro de una seccion.
Widget _muestra() => Theme(
      data: kodigoTema(ThemeData(useMaterial3: false)),
      child: Scaffold(
        body: ListView(children: [
          KodigoBloque(titulo: 'Servicio', children: [
            Row(children: [
              ElevatedButton(onPressed: () {}, child: const Text('Detener'))
            ]),
          ]),
          KodigoBloque(titulo: 'Tema', children: [
            for (final o in ['Claro', 'Oscuro', 'Tema del sistema'])
              Row(children: [
                Radio(value: o, groupValue: 'Claro', onChanged: (_) {}),
                const SizedBox(width: 5),
                Text(o),
              ]),
          ]),
          KodigoBloque(titulo: 'Códec de hardware', children: [
            for (final v in [true, false])
              Row(children: [
                Checkbox(value: v, onChanged: (_) {}),
                const SizedBox(width: 5),
                const Text('Habilitar códec por hardware'),
              ]),
          ]),
          KodigoBloque(titulo: 'Red', children: [
            Row(children: [Switch(value: true, onChanged: (_) {})]),
          ]),
        ]),
      ),
    );

Widget _acerca([void Function(String)? toque]) => SingleChildScrollView(
      child: KodigoAcerca(
        version: '1.5.5',
        fecha: '2026-12-29 18:20',
        huella: '7a87 533d 346b 0bbc 6c5b 5219 3779 ac3a',
        id: '111222333',
        anio: 2026,
        onFuente: () => toque?.call('fuente'),
        onLicencia: () => toque?.call('licencia'),
        onPrivacidad: () => toque?.call('privacidad'),
        onSitio: () => toque?.call('sitio'),
      ),
    );

void main() {
  setUpAll(() async {
    final sora = FontLoader('Sora');
    for (final p in ['400', '600']) {
      sora.addFont(File('assets/sora_$p.ttf')
          .readAsBytes()
          .then((b) => b.buffer.asByteData()));
    }
    await sora.load();
  });

  Future<void> foto(WidgetTester t, String nombre, Size tam, Widget w) async {
    t.view.physicalSize = tam;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(w);
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
      await Future.delayed(const Duration(milliseconds: 200));
    });
    await t.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('kodigo/$nombre.png'));
  }

  const normal = Size(960, 620);
  const chica = Size(760, 480);

  testWidgets('inicio', (t) => foto(t, 'inicio', normal, _app(KodigoVista.inicio)));
  testWidgets('primera vez', (t) => foto(t, 'primera_vez', normal,
      _app(KodigoVista.inicio, recientes: const [], accion: 'Instalar', falta: true)));
  testWidgets('ayuda', (t) => foto(t, 'ayuda', normal, _app(KodigoVista.ayuda)));
  testWidgets('ajustes', (t) =>
      foto(t, 'ajustes', normal, _app(KodigoVista.ajustes, clave: null)));
  testWidgets('inicio chica', (t) => foto(t, 'inicio_chica', chica,
      _app(KodigoVista.inicio, id: '373 851 935', accion: 'Actualizar')));
  testWidgets('seccion', (t) => foto(t, 'seccion', normal,
      _app(KodigoVista.seccion, titulo: 'General e idioma', seccion: _muestra())));
  testWidgets('acerca', (t) => foto(t, 'acerca', normal,
      _app(KodigoVista.seccion, titulo: 'Acerca de', seccion: _acerca())));
  testWidgets('sin internet', (t) => foto(t, 'sin_internet', chica,
      _app(KodigoVista.inicio, recientes: const [], accion: 'Instalar',
          estado: ('Sin internet', kRojo))));

  test('estado de conexion', () {
    String e({bool d = false, bool i = true, bool l = false, bool c = false}) =>
        kodigoEstado(detenido: d, internet: i, listo: l, conectando: c).$1;
    expect(e(d: true, i: false), 'Servicio detenido');
    expect(e(i: false, l: true), 'Sin internet');
    expect(e(l: true), 'Listo');
    expect(e(c: true), 'Conectando…');
    expect(e(), 'Sin servidor');
  });

  testWidgets('acerca conserva la licencia', (t) async {
    t.view.physicalSize = normal;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final toques = <String>[];
    await t.pumpWidget(
        _app(KodigoVista.seccion, titulo: 'Acerca de', seccion: _acerca(toques.add)));
    expect(find.textContaining('Purslane Tech Pte. Ltd.'), findsOneWidget);
    expect(find.textContaining('NO WARRANTY'), findsOneWidget);
    await t.ensureVisible(find.text('Source code'));
    await t.tap(find.text('Source code'));
    expect(toques, ['fuente']);
  });

  testWidgets('ayuda chica', (t) => foto(t, 'ayuda_chica', chica, _app(KodigoVista.ayuda)));

  testWidgets('los botones responden', (t) async {
    t.view.physicalSize = normal;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final toques = <String>[];
    await t.pumpWidget(_app(KodigoVista.inicio, toque: toques.add));
    for (final b in ['Conectar', 'Archivos', 'Ayuda', 'Tienda', 'Ejemplo 1']) {
      await t.tap(find.text(b));
      await t.pump();
    }
    await t.tap(find.byTooltip('Copiar ID'));
    await t.tap(find.byTooltip('Cambiar contraseña'));
    await t.tap(find.byTooltip('Ajustes'));
    await t.tap(find.byTooltip('Minimizar'));
    await t.tap(find.byTooltip('Cerrar'));
    await t.enterText(find.byType(TextField), '123');
    await t.testTextInput.receiveAction(TextInputAction.go);
    expect(toques, [
      'conectar', 'archivos', 'ayuda', 'tienda', '111 222 333',
      'copiar', 'girar', 'ajustes', 'min', 'cerrar', 'conectar'
    ]);
  });
}
