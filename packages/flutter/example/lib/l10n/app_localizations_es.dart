// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get readingTime => '4 min de lectura';

  @override
  String get aChangeIsQuotedBeforeIt => 'Un cambio se cotiza antes de empezar.';

  @override
  String get aFixedScopeHasAFixed => 'Un alcance fijo tiene un precio fijo.';

  @override
  String get aMadeUpNote => 'Una nota inventada.';

  @override
  String get aScreenReaderReadsOneMore =>
      'Un lector de pantalla lee una frase más después de esta.';

  @override
  String get actions => 'Acciones';

  @override
  String get agreeOnTheScopeFirst => 'Primero acordar el alcance.';

  @override
  String get alerts => 'Alertas';

  @override
  String get anEntry => 'Un registro';

  @override
  String get anExample => 'Un ejemplo';

  @override
  String answer(String answer) {
    String _temp0 = intl.Intl.selectLogic(answer, {
      'kept': 'conservada',
      'deleted': 'eliminada',
      'other': 'ninguna',
    });
    return 'Respuesta: $_temp0';
  }

  @override
  String get appearance => 'Apariencia';

  @override
  String get area => 'Zona';

  @override
  String get average0To10 => 'Promedio, 0 a 10';

  @override
  String get bell => 'Campana';

  @override
  String get both => 'Ambos';

  @override
  String get brand => 'Marca';

  @override
  String get calendar => 'Calendario';

  @override
  String get cancel => 'Cancelar';

  @override
  String cell(int number) {
    return 'Celda $number';
  }

  @override
  String get chooseADateAndTime => 'Elegir fecha y hora';

  @override
  String get chooseOne => 'Elige una';

  @override
  String chosenDate(String date) {
    return 'Elegido: $date';
  }

  @override
  String get clearScore => 'Borrar puntaje';

  @override
  String get clearTheSearch => 'Borrar la búsqueda';

  @override
  String get content => 'Contenido';

  @override
  String get controls => 'Controles';

  @override
  String get controlsCategories => 'Categorías de controles';

  @override
  String get dark => 'Oscuro';

  @override
  String get darkMode => 'Modo oscuro';

  @override
  String get data => 'Datos';

  @override
  String get day => 'Día';

  @override
  String get decrease => 'Disminuir';

  @override
  String get delete => 'Eliminar';

  @override
  String get deleteEntry => 'Eliminar registro';

  @override
  String get deleteThisEntry => '¿Eliminar este registro?';

  @override
  String get demo => 'Ejemplo';

  @override
  String get demoSections => 'Secciones de ejemplo';

  @override
  String get disabled => 'Desactivado';

  @override
  String get display => 'Vistas';

  @override
  String get displayCategories => 'Categorías de vistas';

  @override
  String get done => 'Listo';

  @override
  String get entriesThisMonth => 'Registros del mes';

  @override
  String get entriesThisWeekMadeUp => 'Registros de la semana, inventados';

  @override
  String get entryDetails => 'Detalle del registro';

  @override
  String get entryNotSaved => 'No se guardó el registro';

  @override
  String get entrySaved => 'Registro guardado';

  @override
  String get error => 'Error';

  @override
  String get everyDay => 'Cada día';

  @override
  String get everyWeek => 'Cada semana';

  @override
  String get feedback => 'Avisos';

  @override
  String get feedbackCategories => 'Categorías de avisos';

  @override
  String get files => 'Archivos';

  @override
  String get first => 'Primero';

  @override
  String get fiveEntriesAllMadeUp => 'Cinco registros, todos inventados.';

  @override
  String get fourDestinations => 'Cuatro destinos';

  @override
  String get frequency => 'Frecuencia';

  @override
  String get gear => 'Engranaje';

  @override
  String get highest => 'Máximo';

  @override
  String highestValue(String value) {
    return 'máximo $value';
  }

  @override
  String get history => 'Historial';

  @override
  String get home => 'Inicio';

  @override
  String get house => 'Casa';

  @override
  String get howThePriceIsSet => 'Cómo se fija el precio';

  @override
  String get increase => 'Aumentar';

  @override
  String get information => 'Información';

  @override
  String get inputs => 'Entradas';

  @override
  String get itIsMadeUpAndNothing => 'Es inventado y no se borra nada.';

  @override
  String get keep => 'Conservar';

  @override
  String get keepsAReadingWidthCentred =>
      'Mantiene un ancho de lectura, centrado';

  @override
  String get language => 'Idioma';

  @override
  String get layout => 'Estructura';

  @override
  String get left => 'Izquierdo';

  @override
  String get stackLeft => 'Izquierda';

  @override
  String get leftKnee => 'Rodilla izquierda';

  @override
  String get light => 'Claro';

  @override
  String get lowerBack => 'Espalda baja';

  @override
  String get madeUpTapIt => 'Inventado. Tócalo.';

  @override
  String get main => 'Principal';

  @override
  String get menu => 'Menú';

  @override
  String get moderate => 'Moderado';

  @override
  String get monday => 'Lunes';

  @override
  String get most => 'Máximo';

  @override
  String get name => 'Nombre';

  @override
  String get navigation => 'Navegación';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get noArticlesMatch => 'No hay artículos';

  @override
  String get noChangesYet => 'Sin cambios todavía.';

  @override
  String get noEntries => 'sin registros';

  @override
  String get noPain => 'Sin dolor';

  @override
  String get noValue => 'Sin valor';

  @override
  String get none => 'Nada';

  @override
  String get noFiles => 'Ninguno.';

  @override
  String get notAvailable => 'no disponible';

  @override
  String get notAvailableInTheFuture => 'no disponible, es futuro';

  @override
  String get notTheHoursReadThe => ', no las horas. Lee las ';

  @override
  String get notes => 'Notas';

  @override
  String get nothing => 'nada';

  @override
  String get nothingOnThisScreenIsReal => 'Nada en esta pantalla es real.';

  @override
  String get offShowsTwo => 'Apagado muestra dos.';

  @override
  String get oneHourEarlier => 'Una hora antes';

  @override
  String get oneHourLater => 'Una hora después';

  @override
  String get oneMinuteEarlier => 'Un minuto antes';

  @override
  String get oneMinuteLater => 'Un minuto después';

  @override
  String opened(String what) {
    return 'Abierto: $what';
  }

  @override
  String get orWord => 'o';

  @override
  String outOfTen(int value) {
    return '$value de 10';
  }

  @override
  String get overlays => 'Capas';

  @override
  String get paddingSurfaceBorderAndRadius =>
      'Relleno, superficie, borde y radio';

  @override
  String painAnnounce(int value, String word) {
    return '$value de 10, $word';
  }

  @override
  String get painFace0 => 'No duele';

  @override
  String get painFace1 => 'Duele un poco';

  @override
  String get painFace2 => 'Duele un poco más';

  @override
  String get painFace3 => 'Duele aún más';

  @override
  String get painFace4 => 'Duele mucho';

  @override
  String get painFace5 => 'El peor dolor';

  @override
  String get painNow => 'Dolor ahora';

  @override
  String get playsWithEachReminder => 'Suena con cada recordatorio.';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get priceScopeDegree => 'precio = alcance * grado';

  @override
  String get pricingByDegree => 'Precio según el grado';

  @override
  String get profile => 'Perfil';

  @override
  String get projectGuide => 'Guía de proyecto';

  @override
  String get remindMe => 'Recordármelo';

  @override
  String get reminderOff => 'Recordatorio apagado';

  @override
  String get menuLeft => 'Izquierda';

  @override
  String get menuRight => 'Derecha';

  @override
  String get menuForm => 'Forma en ventana ancha';

  @override
  String get compactForm => 'Compacto';

  @override
  String get fullForm => 'Completo';

  @override
  String get hiddenForm => 'Escondido';

  @override
  String get menuPosition => 'Posición del menú';

  @override
  String get expandMenu => 'Ampliar menú';

  @override
  String get hideMenu => 'Ocultar menú';

  @override
  String get showMenu => 'Mostrar menú';

  @override
  String version(String number) {
    return 'Versión $number';
  }

  @override
  String get replayLaunch => 'Repetir la animación de inicio';

  @override
  String get right => 'Derecho';

  @override
  String get stackRight => 'Derecha';

  @override
  String get saveEntry => 'Guardar registro';

  @override
  String get saving => 'Guardando';

  @override
  String get score => 'Puntaje';

  @override
  String get search => 'Buscar';

  @override
  String get searchCleared => 'Búsqueda borrada';

  @override
  String get second => 'Segundo';

  @override
  String selected(String name) {
    return 'Selección: $name';
  }

  @override
  String get send => 'Enviar';

  @override
  String get settings => 'Ajustes';

  @override
  String get shapeOfTheWork => 'forma del trabajo';

  @override
  String get showABarWithTwoOr => 'Ver una barra de dos o cuatro';

  @override
  String get side => 'Lado';

  @override
  String get skip => 'Omitir';

  @override
  String get sound => 'Sonido';

  @override
  String get status => 'Estado';

  @override
  String get success => 'Listo';

  @override
  String get syntheticData => 'Datos inventados';

  @override
  String get system => 'Sistema';

  @override
  String get termsOfUse => 'condiciones de uso';

  @override
  String get theAppItselfIsUsingIt => 'La app la está usando ahora.';

  @override
  String get theConnectionDroppedYourEntryIs =>
      'Se cortó la conexión. Tu registro queda en este teléfono.';

  @override
  String get thePriceFollowsThe => 'El precio sigue la ';

  @override
  String get theSameOnEachSide => 'Igual en los dos lados.';

  @override
  String get thisSentenceIsOnlyForScreen =>
      'Esta frase es solo para lectores de pantalla.';

  @override
  String timeAdjusted(String time) {
    return 'Esa hora es futura. Se cambió a $time, la hora actual.';
  }

  @override
  String get today => 'hoy';

  @override
  String get trash => 'Papelera';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get tryFewerWords => 'Prueba con menos palabras.';

  @override
  String get tuesday => 'Martes';

  @override
  String get turnItOnInYourReminders => 'Actívalo en tus recordatorios.';

  @override
  String get useAMadeUpName => 'Usa un nombre inventado.';

  @override
  String utcAhead(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '1 hora',
    );
    return 'UTC más $_temp0';
  }

  @override
  String utcBehind(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '1 hora',
    );
    return 'UTC menos $_temp0';
  }

  @override
  String get warning => 'Atención';

  @override
  String get weeklySummary => 'Resumen semanal';

  @override
  String get whenDidItStart => '¿Cuándo empezó?';

  @override
  String get whereDoesItHurt => '¿Dónde te duele?';

  @override
  String get whereItWasRecorded => 'Dónde se registró dolor';

  @override
  String get whyThePriceFollowsTheShape =>
      'Por qué el precio sigue la forma del trabajo.';

  @override
  String get worstPain => 'El peor dolor';

  @override
  String get writeAName => 'Escribe un nombre.';

  @override
  String get back => 'Volver';

  @override
  String get showTheAppBar => 'Ver la barra de la app';

  @override
  String get showADrawer => 'Ver un panel lateral';

  @override
  String get scoreWithDecimals => 'Puntaje con decimales';

  @override
  String valueOutOfTen(Object value) {
    return '$value de 10';
  }

  @override
  String get refresh => 'Actualizar';

  @override
  String get refreshing => 'Actualizando';

  @override
  String get listUpdated => 'Lista actualizada';

  @override
  String madeUpEntry(Object number) {
    return 'Registro inventado $number';
  }

  @override
  String get openRefreshDemo => 'Ver la pantalla completa';
}

/// The translations for Spanish Castilian, as used in Latin America and the Caribbean (`es_419`).
class AppLocalizationsEs419 extends AppLocalizationsEs {
  AppLocalizationsEs419() : super('es_419');
}
