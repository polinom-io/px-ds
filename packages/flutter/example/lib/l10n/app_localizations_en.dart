// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get readingTime => '4 min read';

  @override
  String get aChangeIsQuotedBeforeIt => 'A change is quoted before it starts.';

  @override
  String get aFixedScopeHasAFixed => 'A fixed scope has a fixed price.';

  @override
  String get aMadeUpNote => 'A made-up note.';

  @override
  String get aScreenReaderReadsOneMore =>
      'A screen reader reads one more sentence after this one.';

  @override
  String get actions => 'Actions';

  @override
  String get agreeOnTheScopeFirst => 'Agree on the scope first.';

  @override
  String get alerts => 'Alerts';

  @override
  String get anEntry => 'An entry';

  @override
  String get anExample => 'An example';

  @override
  String answer(String answer) {
    String _temp0 = intl.Intl.selectLogic(answer, {
      'kept': 'kept',
      'deleted': 'deleted',
      'other': 'none',
    });
    return 'Answer: $_temp0';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get area => 'Area';

  @override
  String get average0To10 => 'Average, 0 to 10';

  @override
  String get bell => 'Bell';

  @override
  String get both => 'Both';

  @override
  String get brand => 'Brand';

  @override
  String get calendar => 'Calendar';

  @override
  String get cancel => 'Cancel';

  @override
  String cell(int number) {
    return 'Cell $number';
  }

  @override
  String get chooseADateAndTime => 'Choose a date and time';

  @override
  String get chooseOne => 'Choose one';

  @override
  String chosenDate(String date) {
    return 'Chosen: $date';
  }

  @override
  String get clearScore => 'Clear score';

  @override
  String get clearTheSearch => 'Clear the search';

  @override
  String get content => 'Content';

  @override
  String get controls => 'Controls';

  @override
  String get controlsCategories => 'Controls categories';

  @override
  String get dark => 'Dark';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get data => 'Data';

  @override
  String get day => 'Day';

  @override
  String get decrease => 'Decrease';

  @override
  String get delete => 'Delete';

  @override
  String get deleteEntry => 'Delete entry';

  @override
  String get deleteThisEntry => 'Delete this entry?';

  @override
  String get demo => 'Demo';

  @override
  String get demoSections => 'Demo sections';

  @override
  String get disabled => 'Disabled';

  @override
  String get display => 'Display';

  @override
  String get displayCategories => 'Display categories';

  @override
  String get done => 'Done';

  @override
  String get entriesThisMonth => 'Entries this month';

  @override
  String get entriesThisWeekMadeUp => 'Entries this week, made up';

  @override
  String get entryDetails => 'Entry details';

  @override
  String get entryNotSaved => 'Entry not saved';

  @override
  String get entrySaved => 'Entry saved';

  @override
  String get error => 'Error';

  @override
  String get everyDay => 'Every day';

  @override
  String get everyWeek => 'Every week';

  @override
  String get feedback => 'Feedback';

  @override
  String get feedbackCategories => 'Feedback categories';

  @override
  String get files => 'Files';

  @override
  String get first => 'First';

  @override
  String get fiveEntriesAllMadeUp => 'Five entries, all made up.';

  @override
  String get fourDestinations => 'Four destinations';

  @override
  String get frequency => 'Frequency';

  @override
  String get gear => 'Gear';

  @override
  String get highest => 'Highest';

  @override
  String highestValue(String value) {
    return 'highest $value';
  }

  @override
  String get history => 'History';

  @override
  String get home => 'Home';

  @override
  String get house => 'House';

  @override
  String get howThePriceIsSet => 'How the price is set';

  @override
  String get increase => 'Increase';

  @override
  String get information => 'Information';

  @override
  String get inputs => 'Inputs';

  @override
  String get itIsMadeUpAndNothing => 'It is made up, and nothing is deleted.';

  @override
  String get keep => 'Keep';

  @override
  String get keepsAReadingWidthCentred => 'Keeps a reading width, centred';

  @override
  String get language => 'Language';

  @override
  String get layout => 'Layout';

  @override
  String get left => 'Left';

  @override
  String get stackLeft => 'Left';

  @override
  String get leftKnee => 'Left knee';

  @override
  String get light => 'Light';

  @override
  String get lowerBack => 'Lower back';

  @override
  String get madeUpTapIt => 'Made up. Tap it.';

  @override
  String get main => 'Main';

  @override
  String get menu => 'Menu';

  @override
  String get moderate => 'Moderate';

  @override
  String get monday => 'Monday';

  @override
  String get most => 'Most';

  @override
  String get name => 'Name';

  @override
  String get navigation => 'Navigation';

  @override
  String get nextMonth => 'Next month';

  @override
  String get noArticlesMatch => 'No articles match';

  @override
  String get noChangesYet => 'No changes yet.';

  @override
  String get noEntries => 'no entries';

  @override
  String get noPain => 'No pain';

  @override
  String get noValue => 'No value';

  @override
  String get none => 'None';

  @override
  String get noFiles => 'None.';

  @override
  String get notAvailable => 'not available';

  @override
  String get notAvailableInTheFuture => 'not available, in the future';

  @override
  String get notTheHoursReadThe => ', not the hours. Read the ';

  @override
  String get notes => 'Notes';

  @override
  String get nothing => 'nothing';

  @override
  String get nothingOnThisScreenIsReal => 'Nothing on this screen is real.';

  @override
  String get offShowsTwo => 'Off shows two.';

  @override
  String get oneHourEarlier => 'One hour earlier';

  @override
  String get oneHourLater => 'One hour later';

  @override
  String get oneMinuteEarlier => 'One minute earlier';

  @override
  String get oneMinuteLater => 'One minute later';

  @override
  String opened(String what) {
    return 'Opened: $what';
  }

  @override
  String get orWord => 'or';

  @override
  String outOfTen(int value) {
    return '$value of 10';
  }

  @override
  String get overlays => 'Overlays';

  @override
  String get paddingSurfaceBorderAndRadius =>
      'Padding, surface, border and radius';

  @override
  String painAnnounce(int value, String word) {
    return '$value of 10, $word';
  }

  @override
  String get painFace0 => 'No hurt';

  @override
  String get painFace1 => 'Hurts a little';

  @override
  String get painFace2 => 'Hurts a bit more';

  @override
  String get painFace3 => 'Hurts even more';

  @override
  String get painFace4 => 'Hurts a lot';

  @override
  String get painFace5 => 'Hurts worst';

  @override
  String get painNow => 'Pain now';

  @override
  String get playsWithEachReminder => 'Plays with each reminder.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get priceScopeDegree => 'price = scope * degree';

  @override
  String get pricingByDegree => 'Pricing by degree';

  @override
  String get profile => 'Profile';

  @override
  String get projectGuide => 'Project guide';

  @override
  String get remindMe => 'Remind me';

  @override
  String get reminderOff => 'Reminder off';

  @override
  String get menuLeft => 'Left side';

  @override
  String get menuRight => 'Right side';

  @override
  String get menuForm => 'Form on a wide window';

  @override
  String get compactForm => 'Compact';

  @override
  String get fullForm => 'Full';

  @override
  String get hiddenForm => 'Hidden';

  @override
  String get menuPosition => 'Menu position';

  @override
  String get expandMenu => 'Expand menu';

  @override
  String get hideMenu => 'Hide menu';

  @override
  String get showMenu => 'Show menu';

  @override
  String version(String number) {
    return 'Version $number';
  }

  @override
  String get replayLaunch => 'Replay the launch animation';

  @override
  String get right => 'Right';

  @override
  String get stackRight => 'Right';

  @override
  String get saveEntry => 'Save entry';

  @override
  String get saving => 'Saving';

  @override
  String get score => 'Score';

  @override
  String get search => 'Search';

  @override
  String get searchCleared => 'Search cleared';

  @override
  String get second => 'Second';

  @override
  String selected(String name) {
    return 'Selected: $name';
  }

  @override
  String get send => 'Send';

  @override
  String get settings => 'Settings';

  @override
  String get shapeOfTheWork => 'shape of the work';

  @override
  String get showABarWithTwoOr => 'Show a bar with two or four';

  @override
  String get side => 'Side';

  @override
  String get skip => 'Skip';

  @override
  String get sound => 'Sound';

  @override
  String get status => 'Status';

  @override
  String get success => 'Success';

  @override
  String get syntheticData => 'Synthetic data';

  @override
  String get system => 'System';

  @override
  String get termsOfUse => 'terms of use';

  @override
  String get theAppItselfIsUsingIt => 'The app itself is using it now.';

  @override
  String get theConnectionDroppedYourEntryIs =>
      'The connection dropped. Your entry is kept on this phone.';

  @override
  String get thePriceFollowsThe => 'The price follows the ';

  @override
  String get theSameOnEachSide => 'The same on each side.';

  @override
  String get thisSentenceIsOnlyForScreen =>
      'This sentence is only for screen readers.';

  @override
  String timeAdjusted(String time) {
    return 'That time is in the future. Changed to $time, the current time.';
  }

  @override
  String get today => 'today';

  @override
  String get trash => 'Trash';

  @override
  String get tryAgain => 'Try again';

  @override
  String get tryFewerWords => 'Try fewer words.';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get turnItOnInYourReminders => 'Turn it on in your reminders.';

  @override
  String get useAMadeUpName => 'Use a made-up name.';

  @override
  String utcAhead(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return 'UTC plus $_temp0';
  }

  @override
  String utcBehind(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return 'UTC minus $_temp0';
  }

  @override
  String get warning => 'Warning';

  @override
  String get weeklySummary => 'Weekly summary';

  @override
  String get whenDidItStart => 'When did it start?';

  @override
  String get whereDoesItHurt => 'Where does it hurt?';

  @override
  String get whereItWasRecorded => 'Where pain was recorded';

  @override
  String get whyThePriceFollowsTheShape =>
      'Why the price follows the shape of the work.';

  @override
  String get worstPain => 'Worst pain';

  @override
  String get writeAName => 'Write a name.';

  @override
  String get back => 'Back';

  @override
  String get showTheAppBar => 'Show the app bar';

  @override
  String get showADrawer => 'Show a side drawer';

  @override
  String get scoreWithDecimals => 'Score with decimals';

  @override
  String valueOutOfTen(Object value) {
    return '$value out of 10';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get refreshing => 'Refreshing';

  @override
  String get listUpdated => 'List updated';

  @override
  String madeUpEntry(Object number) {
    return 'Made-up entry $number';
  }

  @override
  String get openRefreshDemo => 'Show the full screen';
}

/// The translations for English, as used in the United States (`en_US`).
class AppLocalizationsEnUs extends AppLocalizationsEn {
  AppLocalizationsEnUs() : super('en_US');
}
