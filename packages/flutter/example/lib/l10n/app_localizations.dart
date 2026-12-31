import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('en', 'US'),
    Locale('es'),
    Locale('es', '419'),
  ];

  /// No description provided for @readingTime.
  ///
  /// In es, this message translates to:
  /// **'4 min de lectura'**
  String get readingTime;

  /// No description provided for @aChangeIsQuotedBeforeIt.
  ///
  /// In es, this message translates to:
  /// **'Un cambio se cotiza antes de empezar.'**
  String get aChangeIsQuotedBeforeIt;

  /// No description provided for @aFixedScopeHasAFixed.
  ///
  /// In es, this message translates to:
  /// **'Un alcance fijo tiene un precio fijo.'**
  String get aFixedScopeHasAFixed;

  /// No description provided for @aMadeUpNote.
  ///
  /// In es, this message translates to:
  /// **'Una nota inventada.'**
  String get aMadeUpNote;

  /// No description provided for @aScreenReaderReadsOneMore.
  ///
  /// In es, this message translates to:
  /// **'Un lector de pantalla lee una frase más después de esta.'**
  String get aScreenReaderReadsOneMore;

  /// No description provided for @actions.
  ///
  /// In es, this message translates to:
  /// **'Acciones'**
  String get actions;

  /// No description provided for @agreeOnTheScopeFirst.
  ///
  /// In es, this message translates to:
  /// **'Primero acordar el alcance.'**
  String get agreeOnTheScopeFirst;

  /// No description provided for @alerts.
  ///
  /// In es, this message translates to:
  /// **'Alertas'**
  String get alerts;

  /// No description provided for @anEntry.
  ///
  /// In es, this message translates to:
  /// **'Un registro'**
  String get anEntry;

  /// No description provided for @anExample.
  ///
  /// In es, this message translates to:
  /// **'Un ejemplo'**
  String get anExample;

  /// No description provided for @answer.
  ///
  /// In es, this message translates to:
  /// **'Respuesta: {answer, select, kept{conservada} deleted{eliminada} other{ninguna}}'**
  String answer(String answer);

  /// No description provided for @appearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get appearance;

  /// No description provided for @area.
  ///
  /// In es, this message translates to:
  /// **'Zona'**
  String get area;

  /// No description provided for @average0To10.
  ///
  /// In es, this message translates to:
  /// **'Promedio, 0 a 10'**
  String get average0To10;

  /// No description provided for @bell.
  ///
  /// In es, this message translates to:
  /// **'Campana'**
  String get bell;

  /// No description provided for @both.
  ///
  /// In es, this message translates to:
  /// **'Ambos'**
  String get both;

  /// No description provided for @brand.
  ///
  /// In es, this message translates to:
  /// **'Marca'**
  String get brand;

  /// No description provided for @calendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get calendar;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @cell.
  ///
  /// In es, this message translates to:
  /// **'Celda {number}'**
  String cell(int number);

  /// No description provided for @chooseADateAndTime.
  ///
  /// In es, this message translates to:
  /// **'Elegir fecha y hora'**
  String get chooseADateAndTime;

  /// No description provided for @chooseOne.
  ///
  /// In es, this message translates to:
  /// **'Elige una'**
  String get chooseOne;

  /// No description provided for @chosenDate.
  ///
  /// In es, this message translates to:
  /// **'Elegido: {date}'**
  String chosenDate(String date);

  /// No description provided for @clearScore.
  ///
  /// In es, this message translates to:
  /// **'Borrar puntaje'**
  String get clearScore;

  /// No description provided for @clearTheSearch.
  ///
  /// In es, this message translates to:
  /// **'Borrar la búsqueda'**
  String get clearTheSearch;

  /// No description provided for @content.
  ///
  /// In es, this message translates to:
  /// **'Contenido'**
  String get content;

  /// No description provided for @controls.
  ///
  /// In es, this message translates to:
  /// **'Controles'**
  String get controls;

  /// No description provided for @controlsCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías de controles'**
  String get controlsCategories;

  /// No description provided for @dark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get dark;

  /// No description provided for @darkMode.
  ///
  /// In es, this message translates to:
  /// **'Modo oscuro'**
  String get darkMode;

  /// No description provided for @data.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get data;

  /// No description provided for @day.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get day;

  /// No description provided for @decrease.
  ///
  /// In es, this message translates to:
  /// **'Disminuir'**
  String get decrease;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @deleteEntry.
  ///
  /// In es, this message translates to:
  /// **'Eliminar registro'**
  String get deleteEntry;

  /// No description provided for @deleteThisEntry.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este registro?'**
  String get deleteThisEntry;

  /// No description provided for @demo.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo'**
  String get demo;

  /// No description provided for @demoSections.
  ///
  /// In es, this message translates to:
  /// **'Secciones de ejemplo'**
  String get demoSections;

  /// No description provided for @disabled.
  ///
  /// In es, this message translates to:
  /// **'Desactivado'**
  String get disabled;

  /// No description provided for @display.
  ///
  /// In es, this message translates to:
  /// **'Vistas'**
  String get display;

  /// No description provided for @displayCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías de vistas'**
  String get displayCategories;

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get done;

  /// No description provided for @entriesThisMonth.
  ///
  /// In es, this message translates to:
  /// **'Registros del mes'**
  String get entriesThisMonth;

  /// No description provided for @entriesThisWeekMadeUp.
  ///
  /// In es, this message translates to:
  /// **'Registros de la semana, inventados'**
  String get entriesThisWeekMadeUp;

  /// No description provided for @entryDetails.
  ///
  /// In es, this message translates to:
  /// **'Detalle del registro'**
  String get entryDetails;

  /// No description provided for @entryNotSaved.
  ///
  /// In es, this message translates to:
  /// **'No se guardó el registro'**
  String get entryNotSaved;

  /// No description provided for @entrySaved.
  ///
  /// In es, this message translates to:
  /// **'Registro guardado'**
  String get entrySaved;

  /// No description provided for @error.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @everyDay.
  ///
  /// In es, this message translates to:
  /// **'Cada día'**
  String get everyDay;

  /// No description provided for @everyWeek.
  ///
  /// In es, this message translates to:
  /// **'Cada semana'**
  String get everyWeek;

  /// No description provided for @feedback.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get feedback;

  /// No description provided for @feedbackCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías de avisos'**
  String get feedbackCategories;

  /// No description provided for @files.
  ///
  /// In es, this message translates to:
  /// **'Archivos'**
  String get files;

  /// No description provided for @first.
  ///
  /// In es, this message translates to:
  /// **'Primero'**
  String get first;

  /// No description provided for @fiveEntriesAllMadeUp.
  ///
  /// In es, this message translates to:
  /// **'Cinco registros, todos inventados.'**
  String get fiveEntriesAllMadeUp;

  /// No description provided for @fourDestinations.
  ///
  /// In es, this message translates to:
  /// **'Cuatro destinos'**
  String get fourDestinations;

  /// No description provided for @frequency.
  ///
  /// In es, this message translates to:
  /// **'Frecuencia'**
  String get frequency;

  /// No description provided for @gear.
  ///
  /// In es, this message translates to:
  /// **'Engranaje'**
  String get gear;

  /// No description provided for @highest.
  ///
  /// In es, this message translates to:
  /// **'Máximo'**
  String get highest;

  /// No description provided for @highestValue.
  ///
  /// In es, this message translates to:
  /// **'máximo {value}'**
  String highestValue(String value);

  /// No description provided for @history.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get history;

  /// No description provided for @home.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get home;

  /// No description provided for @house.
  ///
  /// In es, this message translates to:
  /// **'Casa'**
  String get house;

  /// No description provided for @howThePriceIsSet.
  ///
  /// In es, this message translates to:
  /// **'Cómo se fija el precio'**
  String get howThePriceIsSet;

  /// No description provided for @increase.
  ///
  /// In es, this message translates to:
  /// **'Aumentar'**
  String get increase;

  /// No description provided for @information.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get information;

  /// No description provided for @inputs.
  ///
  /// In es, this message translates to:
  /// **'Entradas'**
  String get inputs;

  /// No description provided for @itIsMadeUpAndNothing.
  ///
  /// In es, this message translates to:
  /// **'Es inventado y no se borra nada.'**
  String get itIsMadeUpAndNothing;

  /// No description provided for @keep.
  ///
  /// In es, this message translates to:
  /// **'Conservar'**
  String get keep;

  /// No description provided for @keepsAReadingWidthCentred.
  ///
  /// In es, this message translates to:
  /// **'Mantiene un ancho de lectura, centrado'**
  String get keepsAReadingWidthCentred;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @layout.
  ///
  /// In es, this message translates to:
  /// **'Estructura'**
  String get layout;

  /// No description provided for @left.
  ///
  /// In es, this message translates to:
  /// **'Izquierdo'**
  String get left;

  /// No description provided for @stackLeft.
  ///
  /// In es, this message translates to:
  /// **'Izquierda'**
  String get stackLeft;

  /// No description provided for @leftKnee.
  ///
  /// In es, this message translates to:
  /// **'Rodilla izquierda'**
  String get leftKnee;

  /// No description provided for @light.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get light;

  /// No description provided for @lowerBack.
  ///
  /// In es, this message translates to:
  /// **'Espalda baja'**
  String get lowerBack;

  /// No description provided for @madeUpTapIt.
  ///
  /// In es, this message translates to:
  /// **'Inventado. Tócalo.'**
  String get madeUpTapIt;

  /// No description provided for @main.
  ///
  /// In es, this message translates to:
  /// **'Principal'**
  String get main;

  /// No description provided for @menu.
  ///
  /// In es, this message translates to:
  /// **'Menú'**
  String get menu;

  /// No description provided for @moderate.
  ///
  /// In es, this message translates to:
  /// **'Moderado'**
  String get moderate;

  /// No description provided for @monday.
  ///
  /// In es, this message translates to:
  /// **'Lunes'**
  String get monday;

  /// No description provided for @most.
  ///
  /// In es, this message translates to:
  /// **'Máximo'**
  String get most;

  /// No description provided for @name.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get name;

  /// No description provided for @navigation.
  ///
  /// In es, this message translates to:
  /// **'Navegación'**
  String get navigation;

  /// No description provided for @nextMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get nextMonth;

  /// No description provided for @noArticlesMatch.
  ///
  /// In es, this message translates to:
  /// **'No hay artículos'**
  String get noArticlesMatch;

  /// No description provided for @noChangesYet.
  ///
  /// In es, this message translates to:
  /// **'Sin cambios todavía.'**
  String get noChangesYet;

  /// No description provided for @noEntries.
  ///
  /// In es, this message translates to:
  /// **'sin registros'**
  String get noEntries;

  /// No description provided for @noPain.
  ///
  /// In es, this message translates to:
  /// **'Sin dolor'**
  String get noPain;

  /// No description provided for @noValue.
  ///
  /// In es, this message translates to:
  /// **'Sin valor'**
  String get noValue;

  /// No description provided for @none.
  ///
  /// In es, this message translates to:
  /// **'Nada'**
  String get none;

  /// No description provided for @noFiles.
  ///
  /// In es, this message translates to:
  /// **'Ninguno.'**
  String get noFiles;

  /// No description provided for @notAvailable.
  ///
  /// In es, this message translates to:
  /// **'no disponible'**
  String get notAvailable;

  /// No description provided for @notAvailableInTheFuture.
  ///
  /// In es, this message translates to:
  /// **'no disponible, es futuro'**
  String get notAvailableInTheFuture;

  /// No description provided for @notTheHoursReadThe.
  ///
  /// In es, this message translates to:
  /// **', no las horas. Lee las '**
  String get notTheHoursReadThe;

  /// No description provided for @notes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get notes;

  /// No description provided for @nothing.
  ///
  /// In es, this message translates to:
  /// **'nada'**
  String get nothing;

  /// No description provided for @nothingOnThisScreenIsReal.
  ///
  /// In es, this message translates to:
  /// **'Nada en esta pantalla es real.'**
  String get nothingOnThisScreenIsReal;

  /// No description provided for @offShowsTwo.
  ///
  /// In es, this message translates to:
  /// **'Apagado muestra dos.'**
  String get offShowsTwo;

  /// No description provided for @oneHourEarlier.
  ///
  /// In es, this message translates to:
  /// **'Una hora antes'**
  String get oneHourEarlier;

  /// No description provided for @oneHourLater.
  ///
  /// In es, this message translates to:
  /// **'Una hora después'**
  String get oneHourLater;

  /// No description provided for @oneMinuteEarlier.
  ///
  /// In es, this message translates to:
  /// **'Un minuto antes'**
  String get oneMinuteEarlier;

  /// No description provided for @oneMinuteLater.
  ///
  /// In es, this message translates to:
  /// **'Un minuto después'**
  String get oneMinuteLater;

  /// No description provided for @opened.
  ///
  /// In es, this message translates to:
  /// **'Abierto: {what}'**
  String opened(String what);

  /// No description provided for @orWord.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get orWord;

  /// No description provided for @outOfTen.
  ///
  /// In es, this message translates to:
  /// **'{value} de 10'**
  String outOfTen(int value);

  /// No description provided for @overlays.
  ///
  /// In es, this message translates to:
  /// **'Capas'**
  String get overlays;

  /// No description provided for @paddingSurfaceBorderAndRadius.
  ///
  /// In es, this message translates to:
  /// **'Relleno, superficie, borde y radio'**
  String get paddingSurfaceBorderAndRadius;

  /// No description provided for @painAnnounce.
  ///
  /// In es, this message translates to:
  /// **'{value} de 10, {word}'**
  String painAnnounce(int value, String word);

  /// No description provided for @painFace0.
  ///
  /// In es, this message translates to:
  /// **'No duele'**
  String get painFace0;

  /// No description provided for @painFace1.
  ///
  /// In es, this message translates to:
  /// **'Duele un poco'**
  String get painFace1;

  /// No description provided for @painFace2.
  ///
  /// In es, this message translates to:
  /// **'Duele un poco más'**
  String get painFace2;

  /// No description provided for @painFace3.
  ///
  /// In es, this message translates to:
  /// **'Duele aún más'**
  String get painFace3;

  /// No description provided for @painFace4.
  ///
  /// In es, this message translates to:
  /// **'Duele mucho'**
  String get painFace4;

  /// No description provided for @painFace5.
  ///
  /// In es, this message translates to:
  /// **'El peor dolor'**
  String get painFace5;

  /// No description provided for @painNow.
  ///
  /// In es, this message translates to:
  /// **'Dolor ahora'**
  String get painNow;

  /// No description provided for @playsWithEachReminder.
  ///
  /// In es, this message translates to:
  /// **'Suena con cada recordatorio.'**
  String get playsWithEachReminder;

  /// No description provided for @previousMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get previousMonth;

  /// No description provided for @priceScopeDegree.
  ///
  /// In es, this message translates to:
  /// **'precio = alcance * grado'**
  String get priceScopeDegree;

  /// No description provided for @pricingByDegree.
  ///
  /// In es, this message translates to:
  /// **'Precio según el grado'**
  String get pricingByDegree;

  /// No description provided for @profile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profile;

  /// No description provided for @projectGuide.
  ///
  /// In es, this message translates to:
  /// **'Guía de proyecto'**
  String get projectGuide;

  /// No description provided for @remindMe.
  ///
  /// In es, this message translates to:
  /// **'Recordármelo'**
  String get remindMe;

  /// No description provided for @reminderOff.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio apagado'**
  String get reminderOff;

  /// No description provided for @menuLeft.
  ///
  /// In es, this message translates to:
  /// **'Izquierda'**
  String get menuLeft;

  /// No description provided for @menuRight.
  ///
  /// In es, this message translates to:
  /// **'Derecha'**
  String get menuRight;

  /// No description provided for @menuForm.
  ///
  /// In es, this message translates to:
  /// **'Forma en ventana ancha'**
  String get menuForm;

  /// No description provided for @compactForm.
  ///
  /// In es, this message translates to:
  /// **'Compacto'**
  String get compactForm;

  /// No description provided for @fullForm.
  ///
  /// In es, this message translates to:
  /// **'Completo'**
  String get fullForm;

  /// No description provided for @hiddenForm.
  ///
  /// In es, this message translates to:
  /// **'Escondido'**
  String get hiddenForm;

  /// No description provided for @menuPosition.
  ///
  /// In es, this message translates to:
  /// **'Posición del menú'**
  String get menuPosition;

  /// No description provided for @expandMenu.
  ///
  /// In es, this message translates to:
  /// **'Ampliar menú'**
  String get expandMenu;

  /// No description provided for @hideMenu.
  ///
  /// In es, this message translates to:
  /// **'Ocultar menú'**
  String get hideMenu;

  /// No description provided for @showMenu.
  ///
  /// In es, this message translates to:
  /// **'Mostrar menú'**
  String get showMenu;

  /// No description provided for @version.
  ///
  /// In es, this message translates to:
  /// **'Versión {number}'**
  String version(String number);

  /// No description provided for @replayLaunch.
  ///
  /// In es, this message translates to:
  /// **'Repetir la animación de inicio'**
  String get replayLaunch;

  /// No description provided for @right.
  ///
  /// In es, this message translates to:
  /// **'Derecho'**
  String get right;

  /// No description provided for @stackRight.
  ///
  /// In es, this message translates to:
  /// **'Derecha'**
  String get stackRight;

  /// No description provided for @saveEntry.
  ///
  /// In es, this message translates to:
  /// **'Guardar registro'**
  String get saveEntry;

  /// No description provided for @saving.
  ///
  /// In es, this message translates to:
  /// **'Guardando'**
  String get saving;

  /// No description provided for @score.
  ///
  /// In es, this message translates to:
  /// **'Puntaje'**
  String get score;

  /// No description provided for @search.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get search;

  /// No description provided for @searchCleared.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda borrada'**
  String get searchCleared;

  /// No description provided for @second.
  ///
  /// In es, this message translates to:
  /// **'Segundo'**
  String get second;

  /// No description provided for @selected.
  ///
  /// In es, this message translates to:
  /// **'Selección: {name}'**
  String selected(String name);

  /// No description provided for @send.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get send;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @shapeOfTheWork.
  ///
  /// In es, this message translates to:
  /// **'forma del trabajo'**
  String get shapeOfTheWork;

  /// No description provided for @showABarWithTwoOr.
  ///
  /// In es, this message translates to:
  /// **'Ver una barra de dos o cuatro'**
  String get showABarWithTwoOr;

  /// No description provided for @side.
  ///
  /// In es, this message translates to:
  /// **'Lado'**
  String get side;

  /// No description provided for @skip.
  ///
  /// In es, this message translates to:
  /// **'Omitir'**
  String get skip;

  /// No description provided for @sound.
  ///
  /// In es, this message translates to:
  /// **'Sonido'**
  String get sound;

  /// No description provided for @status.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get status;

  /// No description provided for @success.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get success;

  /// No description provided for @syntheticData.
  ///
  /// In es, this message translates to:
  /// **'Datos inventados'**
  String get syntheticData;

  /// No description provided for @system.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get system;

  /// No description provided for @termsOfUse.
  ///
  /// In es, this message translates to:
  /// **'condiciones de uso'**
  String get termsOfUse;

  /// No description provided for @theAppItselfIsUsingIt.
  ///
  /// In es, this message translates to:
  /// **'La app la está usando ahora.'**
  String get theAppItselfIsUsingIt;

  /// No description provided for @theConnectionDroppedYourEntryIs.
  ///
  /// In es, this message translates to:
  /// **'Se cortó la conexión. Tu registro queda en este teléfono.'**
  String get theConnectionDroppedYourEntryIs;

  /// No description provided for @thePriceFollowsThe.
  ///
  /// In es, this message translates to:
  /// **'El precio sigue la '**
  String get thePriceFollowsThe;

  /// No description provided for @theSameOnEachSide.
  ///
  /// In es, this message translates to:
  /// **'Igual en los dos lados.'**
  String get theSameOnEachSide;

  /// No description provided for @thisSentenceIsOnlyForScreen.
  ///
  /// In es, this message translates to:
  /// **'Esta frase es solo para lectores de pantalla.'**
  String get thisSentenceIsOnlyForScreen;

  /// No description provided for @timeAdjusted.
  ///
  /// In es, this message translates to:
  /// **'Esa hora es futura. Se cambió a {time}, la hora actual.'**
  String timeAdjusted(String time);

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'hoy'**
  String get today;

  /// No description provided for @trash.
  ///
  /// In es, this message translates to:
  /// **'Papelera'**
  String get trash;

  /// No description provided for @tryAgain.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get tryAgain;

  /// No description provided for @tryFewerWords.
  ///
  /// In es, this message translates to:
  /// **'Prueba con menos palabras.'**
  String get tryFewerWords;

  /// No description provided for @tuesday.
  ///
  /// In es, this message translates to:
  /// **'Martes'**
  String get tuesday;

  /// No description provided for @turnItOnInYourReminders.
  ///
  /// In es, this message translates to:
  /// **'Actívalo en tus recordatorios.'**
  String get turnItOnInYourReminders;

  /// No description provided for @useAMadeUpName.
  ///
  /// In es, this message translates to:
  /// **'Usa un nombre inventado.'**
  String get useAMadeUpName;

  /// No description provided for @utcAhead.
  ///
  /// In es, this message translates to:
  /// **'UTC más {hours, plural, =1{1 hora} other{{hours} horas}}'**
  String utcAhead(int hours);

  /// No description provided for @utcBehind.
  ///
  /// In es, this message translates to:
  /// **'UTC menos {hours, plural, =1{1 hora} other{{hours} horas}}'**
  String utcBehind(int hours);

  /// No description provided for @warning.
  ///
  /// In es, this message translates to:
  /// **'Atención'**
  String get warning;

  /// No description provided for @weeklySummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen semanal'**
  String get weeklySummary;

  /// No description provided for @whenDidItStart.
  ///
  /// In es, this message translates to:
  /// **'¿Cuándo empezó?'**
  String get whenDidItStart;

  /// No description provided for @whereDoesItHurt.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde te duele?'**
  String get whereDoesItHurt;

  /// No description provided for @whereItWasRecorded.
  ///
  /// In es, this message translates to:
  /// **'Dónde se registró dolor'**
  String get whereItWasRecorded;

  /// No description provided for @whyThePriceFollowsTheShape.
  ///
  /// In es, this message translates to:
  /// **'Por qué el precio sigue la forma del trabajo.'**
  String get whyThePriceFollowsTheShape;

  /// No description provided for @worstPain.
  ///
  /// In es, this message translates to:
  /// **'El peor dolor'**
  String get worstPain;

  /// No description provided for @writeAName.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre.'**
  String get writeAName;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @showTheAppBar.
  ///
  /// In es, this message translates to:
  /// **'Ver la barra de la app'**
  String get showTheAppBar;

  /// No description provided for @showADrawer.
  ///
  /// In es, this message translates to:
  /// **'Ver un panel lateral'**
  String get showADrawer;

  /// No description provided for @scoreWithDecimals.
  ///
  /// In es, this message translates to:
  /// **'Puntaje con decimales'**
  String get scoreWithDecimals;

  /// No description provided for @valueOutOfTen.
  ///
  /// In es, this message translates to:
  /// **'{value} de 10'**
  String valueOutOfTen(Object value);

  /// No description provided for @refresh.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get refresh;

  /// No description provided for @refreshing.
  ///
  /// In es, this message translates to:
  /// **'Actualizando'**
  String get refreshing;

  /// No description provided for @listUpdated.
  ///
  /// In es, this message translates to:
  /// **'Lista actualizada'**
  String get listUpdated;

  /// No description provided for @madeUpEntry.
  ///
  /// In es, this message translates to:
  /// **'Registro inventado {number}'**
  String madeUpEntry(Object number);

  /// No description provided for @openRefreshDemo.
  ///
  /// In es, this message translates to:
  /// **'Ver la pantalla completa'**
  String get openRefreshDemo;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'en':
      {
        switch (locale.countryCode) {
          case 'US':
            return AppLocalizationsEnUs();
        }
        break;
      }
    case 'es':
      {
        switch (locale.countryCode) {
          case '419':
            return AppLocalizationsEs419();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
