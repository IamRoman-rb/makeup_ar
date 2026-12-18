import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:ar_makeup_app/features/app_lock/data/file_app_lock_store.dart';
import 'package:ar_makeup_app/features/app_lock/data/local_auth_authenticator.dart';
import 'package:ar_makeup_app/features/app_lock/domain/app_lock.dart';
import 'package:ar_makeup_app/features/app_lock/presentation/app_lock_controller.dart';
import 'package:ar_makeup_app/features/auth/data/account_deletion.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/data/profile_photo_store.dart';
import 'package:ar_makeup_app/features/auth/data/secure_session_token_store.dart';
import 'package:ar_makeup_app/features/auth/data/server_auth_api.dart';
import 'package:ar_makeup_app/features/auth/data/server_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/data/server_password_reset.dart';
import 'package:ar_makeup_app/features/auth/data/server_session.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/auth_server.dart';
import 'package:ar_makeup_app/features/auth/domain/password_reset.dart';
import 'package:ar_makeup_app/features/legal/data/server_ai_transfer_consent.dart';
import 'package:ar_makeup_app/features/legal/data/server_policy_consent.dart';
import 'package:ar_makeup_app/features/legal/domain/ai_transfer_consent.dart';
import 'package:ar_makeup_app/features/legal/domain/legal_info.dart';
import 'package:ar_makeup_app/features/legal/domain/policy_consent.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/data/drift_catalog_repository.dart';
import 'package:ar_makeup_app/features/catalog/data/drift_catalog_sync.dart';
import 'package:ar_makeup_app/features/catalog/data/server_catalog_api.dart';
import 'package:ar_makeup_app/features/catalog/domain/catalog_look.dart';
import 'package:ar_makeup_app/features/catalog/domain/catalog_sync.dart';
import 'package:ar_makeup_app/features/my_looks/data/drift_ai_look_repository.dart';
import 'package:ar_makeup_app/features/my_looks/domain/ai_look.dart';
import 'package:ar_makeup_app/features/coach/data/server_coach_assistant.dart';
import 'package:ar_makeup_app/features/coach/domain/coach_assistant.dart';
import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:ar_makeup_app/shared/data/local_db/database_cipher.dart';
import 'package:ar_makeup_app/shared/data/local_db/database_key.dart';
import 'package:ar_makeup_app/shared/theme/theme_controller.dart';
import 'package:ar_makeup_app/startup_trace.dart';

/// Servicios de la app: la base local, los repositorios y el servidor.
///
/// Arrancan después de runApp, en paralelo con el splash (docs/ar_engine/
/// STARTUP.md). La base se abre en un isolate de fondo (drift_flutter) y la
/// primera consulta (la sesión guardada) espera a que esté lista.
abstract final class AppServices {
  static Future<void>? _ready;
  static AppDatabase? _database;
  static IAuthRepository? _auth;
  static ICatalogRepository? _catalog;
  static ICatalogSync? _catalogSync;
  static ISavedLooksRepository? _savedLooks;
  static ProfilePhotoStore? _photos;

  /// Servidor (cuentas, VIP y guía con IA), si la app se compiló con
  /// AI_SERVER_URL. Sin él, las cuentas son solo locales y no hay IA.
  static AiServerClient? _aiServer = AiServerClient.fromEnvironment();
  static ServerSession? _serverSession;
  static ICoachAssistant? _coachAssistant;

  /// Modo día/noche. Existe desde el arranque (en el modo del sistema) y
  /// [ready] carga el elegido, así el splash no parpadea al cambiar.
  static ThemeController theme = ThemeController(FileThemePreferenceStore());

  /// Bloqueo con el bloqueo del teléfono (feature app_lock). Inerte hasta que
  /// [ready] lo carga: los tests que no pasan por [ready] no bloquean nada.
  // Mantener el bloqueo activo en todas las compilaciones normales. CI puede
  // apagarlo explícitamente para capturar el flujo de la app en simuladores,
  // donde LocalAuthentication no representa a una persona real.
  static const bool _appLockEnabledByDefault =
      bool.fromEnvironment('APP_LOCK_ENABLED_BY_DEFAULT', defaultValue: true);
  static AppLockController appLock = AppLockController(
    FileAppLockStore(),
    LocalAuthAuthenticator(),
    policy: const AppLockPolicy(enabledByDefault: _appLockEnabledByDefault),
  );

  /// Clave de la base local cifrada (Keystore en Android, Keychain en iOS).
  static IDatabaseKeyStore databaseKeys = const PlatformDatabaseKeyStore();

  /// Completa cuando todo está listo; si falla, el splash ofrece [retry].
  static Future<void> get ready => _ready ??= _init();

  /// Vuelve a intentar después de un error.
  static Future<void> retry() {
    _ready = null;
    return ready;
  }

  static Future<void> _init() async {
    // Un reintento no abre la base dos veces si la primera vez llegó a hacerlo.
    // El modo guardado se lee en paralelo con la base; si falla, queda el del
    // sistema (no frena el arranque).
    final themeLoaded = theme.load().catchError((Object _) {});
    final lockLoaded = appLock.load();
    final file = await AppDatabase.defaultFile();
    final wasPlain = await _isPlainSqlite(file);
    AppUser? user;
    for (var attempt = 0;; attempt++) {
      final database = _database ??= AppDatabase.open(
        keyHex: await _databaseKey(file),
        seed: CatalogSeed.insertPresets,
        presetSync: CatalogSeed.syncPresets,
      );
      final auth = _auth ??= _authRepository(database);
      try {
        user = await auth.restoreSession();
        break;
      } catch (e) {
        // La base no abrió: el reintento la abre de cero, no reusa la rota.
        _database = null;
        _auth = null;
        _catalog = null;
        _catalogSync = null;
        _savedLooks = null;
        await database.close().catchError((Object _) {});
        // La clave guardada no la abre (se perdió la del Keystore): se aparta
        // y se arranca con una base nueva, una sola vez por arranque.
        if (attempt == 0 && '$e'.contains(DatabaseKeyMismatch.marker)) {
          await _setAside(file);
          await databaseKeys.reset();
          continue;
        }
        rethrow;
      }
    }
    // Primer arranque con la base cifrada: estaba en claro y se cifró en el lugar.
    if (wasPlain) StartupTrace.mark('db_encrypt');
    StartupTrace.mark('db');
    await themeLoaded;
    await lockLoaded;
    if (user != null) unawaited(refreshVip(user.id));
    // En segundo plano: el splash no lo espera y sin red sigue lo que hay.
    unawaited(syncCatalog());
  }

  static Future<String> _databaseKey(File file) async {
    try {
      return await databaseKeys.loadOrCreate();
    } on DatabaseKeyLost {
      await _setAside(file);
      await databaseKeys.reset();
      return databaseKeys.loadOrCreate();
    }
  }

  /// Los primeros 16 bytes de una base SQLite sin cifrar.
  static Future<bool> _isPlainSqlite(File file) async {
    try {
      if (!await file.exists()) return false;
      final raf = await file.open();
      try {
        final head = await raf.read(16);
        return String.fromCharCodes(head) == 'SQLite format 3\u0000';
      } finally {
        await raf.close();
      }
    } on FileSystemException {
      return false;
    }
  }

  /// No borra nada: renombra la base que ya no abre (y su journal), por si la
  /// clave aparece de nuevo.
  static Future<void> _setAside(File file) async {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    for (final suffix in const ['', '-journal', '-wal', '-shm']) {
      final f = File('${file.path}$suffix');
      if (await f.exists()) await f.rename('${file.path}.unreadable-$stamp$suffix');
    }
    debugPrint('makeup_db: la base local no abre con la clave guardada; quedó apartada y se crea una nueva');
  }

  /// Con servidor, cuentas del servidor (VIP)
  /// con la base como espejo; sin él, cuentas solo locales.
  static IAuthRepository _authRepository(AppDatabase database) {
    final local = DriftAuthRepository(database);
    final server = _aiServer;
    if (server == null) {
      debugPrint('makeup_auth: sin AI_SERVER_URL, cuentas solo en este teléfono');
      return local;
    }
    final api = ServerAuthApi(server);
    final session = _serverSession ??= ServerSession(api, SecureSessionTokenStore());
    return ServerAuthRepository(local: local, server: api, session: session);
  }

  static AppDatabase get database => _database ?? (throw StateError('AppServices.ready todavía no terminó'));

  static IAuthRepository get auth => _auth ?? (throw StateError('AppServices.ready todavía no terminó'));

  static IPasswordReset? _passwordReset;

  /// "Olvidé mi contraseña" (código por mail del servidor de cuentas); null
  /// sin servidor: las cuentas solo locales no tienen cómo probar que el
  /// email es de quien lo pide.
  static IPasswordReset? get passwordReset {
    final override = _passwordReset;
    if (override != null) return override;
    final server = _aiServer;
    return server == null ? null : ServerPasswordReset(ServerAuthApi(server));
  }

  static ICatalogRepository get catalog => _catalog ??= DriftCatalogRepository(database);

  /// Catálogo del servidor; null sin servidor (quedan los presets locales).
  static ICatalogSync? get catalogSync {
    final server = _aiServer;
    if (server == null) return null;
    return _catalogSync ??= DriftCatalogSync(database, ServerCatalogApi(server));
  }

  /// Trae el catálogo del servidor a la base (docs/ar_engine/CATALOG_API.md
  /// §7): al arrancar y al volver a primer plano si pasaron más de
  /// [catalogSyncEvery]. Un solo pedido a la vez; sin red o si el servidor
  /// falla, queda lo que hay. Nunca en la cámara ni por frame.
  static Future<void> syncCatalog() {
    final running = _catalogSyncing;
    if (running != null) return running;
    final sync = catalogSync;
    if (sync == null) return Future<void>.value();
    _lastCatalogSync = DateTime.now();
    return _catalogSyncing = () async {
      try {
        final report = await sync.sync();
        debugPrint('CATALOG version=${report.version} applied=${report.applied} '
            'rejected=${report.rejected} deleted=${report.deleted} reset=${report.fullReset}');
      } on CatalogRemoteException catch (e) {
        debugPrint('CATALOG sin cambios (${e.error.name})');
      } catch (e) {
        debugPrint('CATALOG error: $e');
      } finally {
        _catalogSyncing = null;
      }
    }();
  }

  static const Duration catalogSyncEvery = Duration(minutes: 10);
  static Future<void>? _catalogSyncing;
  static DateTime? _lastCatalogSync;

  static ISavedLooksRepository get savedLooks => _savedLooks ??= DriftSavedLooksRepository(database);

  static ProfilePhotoStore get photos => _photos ??= ProfilePhotoStore();

  /// Borrado de la cuenta en la base y las fotos.
  static AccountDeletion accountDeletion() => AccountDeletion(auth: auth, photos: photos);

  /// Migración de cuentas locales de antes del servidor; null sin servidor.
  static IAccountMigration? get accountMigration => switch (_auth) {
        final IAccountMigration migration => migration,
        _ => null,
      };

  /// Las cuentas viven en el servidor (borrar la cuenta pide la contraseña).
  static bool get accountsOnServer => _auth is ServerAuthRepository;

  /// La sesión se cerró sola (venció o era de la versión solo local): el
  /// login lo explica una vez.
  static bool takeSessionReset() {
    final auth = _auth;
    if (auth is! ServerAuthRepository || !auth.sessionWasReset) return false;
    auth.acknowledgeSessionReset();
    return true;
  }

  /// Preguntas a la guía con IA; null sin servidor (la guía sigue con sus
  /// reglas).
  static ICoachAssistant? get coachAssistant {
    final existing = _coachAssistant;
    if (existing != null) return existing;
    final server = _aiServer;
    final session = _serverSession;
    if (server == null || session == null) return null;
    return _coachAssistant = ServerCoachAssistant(
      server,
      session.authorized,
      signedIn: () => _auth?.currentUser != null && session.hasTokens,
    );
  }

  /// Looks creados con IA antes de que la creación pasara al servidor; solo
  /// para la exportación de datos y el borrado de la cuenta.
  static IAiLookRepository aiLooks(String userId) => DriftAiLookRepository(database, userId: userId);

  static IPolicyConsent? _policyConsent;

  /// Aceptaciones de términos y privacidad en el servidor; null sin servidor
  /// (las cuentas solo locales no tienen dónde guardar la prueba).
  static IPolicyConsent? get policyConsent {
    final existing = _policyConsent;
    if (existing != null) return existing;
    final server = _aiServer;
    final session = _serverSession;
    if (server == null || session == null) return null;
    return _policyConsent = ServerPolicyConsent(server, session.authorized);
  }

  static IAiTransferConsent? _aiTransferConsent;

  /// Consentimiento para mandar las preguntas de Guíame a Anthropic (EE.UU.);
  /// null sin servidor (sin servidor no hay IA).
  static IAiTransferConsent? get aiTransferConsent {
    final existing = _aiTransferConsent;
    if (existing != null) return existing;
    final server = _aiServer;
    final session = _serverSession;
    if (server == null || session == null) return null;
    return _aiTransferConsent = ServerAiTransferConsent(server, session.authorized);
  }

  static String? _aiTransferGrantedFor;

  /// La cuenta con sesión ya dio el consentimiento de Guíame (lo confirmó el
  /// servidor en esta ejecución): no se vuelve a preguntar al abrir la guía.
  static bool get aiTransferGranted {
    final id = _auth?.currentUser?.id;
    return id != null && id == _aiTransferGrantedFor;
  }

  static set aiTransferGranted(bool granted) => _aiTransferGrantedFor = granted ? _auth?.currentUser?.id : null;

  /// Datos legales del build (`--dart-define-from-file=env/legal.json`).
  static LegalInfo legalInfo = const LegalInfo.fromEnvironment();

  /// true: la cuenta aceptó otra versión de términos y privacidad (o
  /// ninguna) y tiene que aceptar la vigente. El catálogo muestra el aviso
  /// que no se puede cerrar sin aceptar (PolicyUpdateDialog).
  static final ValueNotifier<bool> policyUpdatePending = ValueNotifier(false);

  /// Pregunta al servidor qué versión aceptó la cuenta. Sin servidor, sin
  /// sesión o sin red no cambia nada (se vuelve a mirar en el próximo
  /// refresco); nunca lanza.
  static Future<void> checkPolicyConsent() async {
    final consent = policyConsent;
    if (consent == null || _auth?.currentUser == null) {
      policyUpdatePending.value = false;
      return;
    }
    try {
      final accepted = await consent.accepted();
      policyUpdatePending.value = PolicyConsentRules.needsAcceptance(current: legalInfo.policyVersion, accepted: accepted);
    } on Object catch (e) {
      debugPrint('CONSENT no se pudo consultar: $e');
    }
  }

  /// La persona aceptó la versión vigente: queda registrada en el servidor
  /// con la fecha y hora. null si salió bien.
  static Future<PolicyConsentFailure?> acceptPolicy() async {
    final consent = policyConsent;
    if (consent == null) return PolicyConsentFailure.unavailable;
    try {
      await consent.accept(legalInfo.policyVersion);
      policyUpdatePending.value = false;
      return null;
    } on PolicyConsentException catch (e) {
      return e.failure;
    } on Object {
      return PolicyConsentFailure.unavailable;
    }
  }

  /// Después de abrir sesión: trae su VIP.
  static Future<void> afterSignIn(String userId) {
    // Lo pendiente era de la sesión anterior: lo decide el servidor para esta.
    policyUpdatePending.value = false;
    return refreshVip(userId);
  }

  /// El VIP se compra fuera de la app y vive en el servidor; la app solo lo
  /// lee (GET /v1/account). Sin servidor o sin red, queda el último valor
  /// guardado. Se llama al arrancar, después de entrar y al volver la app a
  /// primer plano (si pasaron más de [vipRefreshEvery]).
  static Future<void> refreshVip(String userId) async {
    final auth = _auth;
    if (auth == null || auth.currentUser?.id != userId) return;
    _lastVipRefresh = DateTime.now();
    await auth.syncAccount();
    await checkPolicyConsent();
  }

  static const Duration vipRefreshEvery = Duration(minutes: 10);
  static DateTime? _lastVipRefresh;

  /// La app volvió a primer plano: refresca el VIP y el catálogo si hace
  /// rato que no.
  static Future<void> onResumed() async {
    final now = DateTime.now();
    final lastCatalog = _lastCatalogSync;
    final catalog = _database != null && (lastCatalog == null || now.difference(lastCatalog) >= catalogSyncEvery)
        ? syncCatalog()
        : Future<void>.value();
    final user = _auth?.currentUser;
    final last = _lastVipRefresh;
    if (user != null && (last == null || now.difference(last) >= vipRefreshEvery)) await refreshVip(user.id);
    await catalog;
  }

  /// Tests: base en memoria y repositorios a medida, sin [ready].
  @visibleForTesting
  static void useForTesting({
    required AppDatabase database,
    required IAuthRepository auth,
    ICatalogRepository? catalog,
    ISavedLooksRepository? savedLooks,
    ProfilePhotoStore? photos,
    ICoachAssistant? coachAssistant,
    IPasswordReset? passwordReset,
    IPolicyConsent? policyConsent,
    IAiTransferConsent? aiTransferConsent,
    LegalInfo legalInfo = const LegalInfo(),
  }) {
    _ready = Future<void>.value();
    _database = database;
    _auth = auth;
    _catalog = catalog;
    _catalogSync = null;
    _catalogSyncing = null;
    _lastCatalogSync = null;
    _savedLooks = savedLooks;
    _photos = photos;
    // Sin servidor salvo que el test lo pida.
    _aiServer = null;
    _serverSession = null;
    _coachAssistant = coachAssistant;
    _passwordReset = passwordReset;
    _policyConsent = policyConsent;
    _aiTransferConsent = aiTransferConsent;
    _aiTransferGrantedFor = null;
    AppServices.legalInfo = legalInfo;
    policyUpdatePending.value = false;
  }
}
