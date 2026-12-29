// Pantalla de inicio de KODIGO REMOTO: une la interfaz (kodigo_ui.dart) con RustDesk.
// Parte de una version modificada de RustDesk, licencia AGPL-3.0.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/formatter/id_formatter.dart';
import 'package:flutter_hbb/common/widgets/dialog.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';
import 'package:flutter_hbb/desktop/pages/kodigo_ui.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:flutter_hbb/utils/multi_window_manager.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/window_manager.dart';

const _whatsapp = '50238460334';
const _tienda = 'https://somoskodigo.com';
const _fuenteCodigo =
    'https://github.com/jsonIxchop/kodigo-remoto/tree/kodigo';
const _opcionVentana = 'kodigo-ventana-2';

class KodigoInicio extends StatefulWidget {
  final String error;
  final RxBool servicioDetenido;
  const KodigoInicio(
      {Key? key, required this.error, required this.servicioDetenido})
      : super(key: key);

  @override
  State<KodigoInicio> createState() => _KodigoInicioState();
}

class _KodigoInicioState extends State<KodigoInicio> with WindowListener {
  final _id = IDTextEditingController();
  final _foco = FocusNode();
  var _vista = KodigoVista.inicio;
  var _falta = false;
  var _copiado = false;
  var _version = '';
  var _minimizada = false;
  Timer? _relojEstado;
  Timer? _relojCopia;

  @override
  void initState() {
    super.initState();
    // connect() escribe aqui el ID cuando se conecta desde otra parte.
    Get.put<IDTextEditingController>(_id);
    windowManager.addListener(this);
    _relojEstado =
        periodic_immediate(const Duration(seconds: 1), _actualizarEstado);
    bind.mainLoadRecentPeers();
    bind.mainGetVersion().then((v) {
      if (mounted) setState(() => _version = v);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepararVentana());
  }

  @override
  void dispose() {
    _relojEstado?.cancel();
    _relojCopia?.cancel();
    windowManager.removeListener(this);
    if (Get.isRegistered<IDTextEditingController>()) {
      Get.delete<IDTextEditingController>();
    }
    _id.dispose();
    _foco.dispose();
    super.dispose();
  }

  Future<void> _prepararVentana() async {
    await windowManager.setMinimumSize(const Size(760, 480));
    // Solo la primera vez: la ventana guardada de versiones anteriores era mas chica.
    if (bind.mainGetLocalOption(key: _opcionVentana) != 'Y') {
      await bind.mainSetLocalOption(key: _opcionVentana, value: 'Y');
      // Despues de que RustDesk restaura el tamano guardado.
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      final tam = await windowManager.getSize();
      if (tam.width < 960 || tam.height < 620) {
        await windowManager.setSize(const Size(960, 620));
        await windowManager.center();
      }
    }
  }

  // Lo mismo que hacia la pantalla de conexion original.
  @override
  void onWindowEvent(String eventName) {
    super.onWindowEvent(eventName);
    if (eventName == 'minimize') {
      _minimizada = true;
    } else if (eventName == 'maximize' || eventName == 'restore') {
      if (_minimizada && isWindows) Get.forceAppUpdate();
      _minimizada = false;
    }
  }

  @override
  void onWindowEnterFullScreen() {
    stateGlobal.resizeEdgeSize.value = 0;
  }

  @override
  void onWindowLeaveFullScreen() {
    stateGlobal.resizeEdgeSize.value = stateGlobal.isMaximized.isTrue
        ? kMaximizeEdgeSize
        : windowResizeEdgeSize;
  }

  @override
  void onWindowClose() {
    super.onWindowClose();
    bind.mainOnMainWindowClose();
  }

  Future<void> _actualizarEstado() async {
    final estado =
        jsonDecode(await bind.mainGetConnectStatus()) as Map<String, dynamic>;
    stateGlobal.svcStatus.value = switch (estado['status_num']) {
      0 => SvcStatus.connecting,
      1 => SvcStatus.ready,
      _ => SvcStatus.notReady,
    };
    final video = estado['video_conn_count'];
    if (video is int) stateGlobal.videoConnCount.value = video;
  }

  void _ir(KodigoVista v) => setState(() {
        _vista = v;
        _falta = false;
      });

  void _copiar() {
    Clipboard.setData(ClipboardData(text: trimID(gFFI.serverModel.serverId.text)));
    setState(() => _copiado = true);
    _relojCopia?.cancel();
    _relojCopia = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copiado = false);
    });
  }

  void _conectar({bool archivos = false}) {
    if (_id.id.isEmpty) {
      setState(() => _falta = true);
      _foco.requestFocus();
      return;
    }
    connect(context, _id.id, isFileTransfer: archivos);
  }

  void _abrir(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  String get _enlaceAyuda {
    final id = gFFI.serverModel.serverId.text.trim();
    final texto = 'Hola Kodigo, necesito ayuda. Mi ID: $id';
    return 'https://wa.me/$_whatsapp?text=${Uri.encodeComponent(texto)}';
  }

  Future<void> _pedirPermiso(bool si) async {
    await gFFI.serverModel.setApproveMode(si ? 'click' : defaultOptionApproveMode);
    await gFFI.serverModel.updatePasswordModel();
    if (mounted) setState(() {});
  }

  Future<void> _menuReciente(KodigoReciente r, Offset donde) async {
    final elegido = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(donde.dx, donde.dy, donde.dx, donde.dy),
      items: const [
        PopupMenuItem(value: 'nombre', child: Text('Cambiar nombre')),
        PopupMenuItem(value: 'quitar', child: Text('Quitar de recientes')),
      ],
    );
    if (elegido == 'nombre') {
      renameDialog(
        oldName: bind.mainGetPeerOptionSync(id: r.id, key: 'alias'),
        onSubmit: (nuevo) async {
          await bind.mainSetPeerAlias(id: r.id, alias: nuevo);
          bind.mainLoadRecentPeers();
        },
      );
    } else if (elegido == 'quitar') {
      await bind.mainRemovePeer(id: r.id);
      bind.mainLoadRecentPeers();
    }
  }

  List<KodigoReciente> get _recientes => gFFI.recentPeersModel.peers
      .take(9)
      .map((p) => KodigoReciente(
          p.id,
          p.alias.isNotEmpty
              ? p.alias
              : p.hostname.isNotEmpty
                  ? p.hostname
                  : formatID(p.id)))
      .toList();

  /// Instalar, actualizar o iniciar el servicio, cuando haga falta.
  (String, VoidCallback)? _accion(bool detenido) {
    if (detenido) return ('Iniciar', () => start_service(true));
    if (!isWindows || bind.isDisableInstallation()) return null;
    if (!bind.mainIsInstalled()) {
      return (
        'Instalar',
        () async {
          await rustDeskWinManager.closeAllSubWindows();
          bind.mainGotoInstall();
        }
      );
    }
    if (bind.mainIsInstalledLowerVersion()) {
      return (
        'Actualizar',
        () async {
          await rustDeskWinManager.closeAllSubWindows();
          bind.mainUpdateMe();
        }
      );
    }
    if (!bind.mainIsInstalledDaemon(prompt: false)) {
      return (
        'Iniciar',
        () async {
          await rustDeskWinManager.closeAllSubWindows();
          await start_service(true);
        }
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final servidor = gFFI.serverModel;
    return ListenableBuilder(
      listenable: Listenable.merge([
        servidor,
        servidor.serverId,
        servidor.serverPasswd,
        gFFI.recentPeersModel,
      ]),
      builder: (context, _) => Obx(() {
        final detenido = widget.servicioDetenido.value;
        final conexion = stateGlobal.svcStatus.value;
        final accion = _accion(detenido);
        final conClave = servidor.approveMode != 'click' &&
            servidor.verificationMethod != kUsePermanentPassword;
        return KodigoInicioVista(
          vista: _vista,
          miId: servidor.serverId.text,
          copiado: _copiado,
          clave: conClave ? servidor.serverPasswd.text : null,
          idControl: _id,
          idFoco: _foco,
          idFormato: [
            FilteringTextInputFormatter.singleLineFormatter,
            IDTextInputFormatter(),
          ],
          faltaId: _falta,
          recientes: _recientes,
          punto: detenido || conexion == SvcStatus.notReady
              ? kRojo
              : conexion == SvcStatus.ready
                  ? kVerde
                  : kDorado,
          estado: detenido
              ? 'Servicio detenido'
              : conexion == SvcStatus.ready
                  ? 'Listo'
                  : conexion == SvcStatus.connecting
                      ? 'Conectando…'
                      : 'Sin conexión',
          accion: accion?.$1,
          onAccion: accion?.$2,
          aviso: widget.error.isEmpty ? '' : translate(widget.error),
          pedirPermiso: servidor.approveMode == 'click',
          puedeCambiarPermiso: !isOptionFixed(kOptionApproveMode),
          version: _version,
          enlaceAyuda: _enlaceAyuda,
          onCopiar: _copiar,
          onGirar: () => bind.mainUpdateTemporaryPassword(),
          onCopiarClave: () {
            Clipboard.setData(ClipboardData(text: servidor.serverPasswd.text));
            showToast(translate('Copied'));
          },
          onAyuda: () => _ir(KodigoVista.ayuda),
          onAbrirWhatsApp: () => _abrir(_enlaceAyuda),
          onVolver: () => _ir(KodigoVista.inicio),
          onConectar: _conectar,
          onArchivos: () => _conectar(archivos: true),
          onEscribe: (_) {
            if (_falta) setState(() => _falta = false);
          },
          onReciente: (r) => setState(() {
            _id.id = r.id;
            _falta = false;
          }),
          onMenuReciente: _menuReciente,
          onTienda: () => _abrir(_tienda),
          onAjustes: () => _ir(KodigoVista.ajustes),
          onPedirPermiso: _pedirPermiso,
          onMasAjustes: DesktopTabPage.onAddSetting,
          onFuente: () => _abrir(_fuenteCodigo),
        );
      }),
    );
  }
}
