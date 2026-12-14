/// What the customer's address page should do with the phone's position.
///
/// The rule the app follows: the point comes from the GPS fix the customer is
/// standing on, and the search is the correction for when that fix is refused
/// or too coarse. Nothing here guesses an address; it only decides whether the
/// fix is good enough to be the saved point.
enum AddressPointStatus {
  /// Good enough to save as the exact point.
  good,

  /// Usable, but coarse: say so, and let them adjust the pin by hand.
  weak,

  /// Too coarse to be the point: lead them to the search.
  unusable,

  /// Location is off or refused.
  denied,

  /// No fix yet, or a fix that is not where they are standing now.
  waiting,
}

class AddressPointDecision {
  const AddressPointDecision(
    this.status,
    this.message, {
    this.offerSearch = false,
    this.canSave = true,
  });

  final AddressPointStatus status;

  /// Arabic line shown under the map, in the customer's own words.
  final String message;

  /// Whether the search is offered as the way forward.
  final bool offerSearch;

  /// Whether a point can be saved from this state at all.
  final bool canSave;
}

/// A house is about 20 to 25 m wide, so a fix inside that is good enough to
/// stand as the address. Between that and 60 m it is usable but must be said
/// out loud. Above 60 m it is a street, not a door.
const double kGoodAccuracyM = 25;
const double kWeakAccuracyM = 60;

/// A fix older than this is not where he is standing any more.
const Duration kFreshFix = Duration(seconds: 20);

AddressPointDecision decideAddressPoint({
  required bool hasFix,
  required double? accuracyM,
  required Duration? fixAge,
  required bool serviceEnabled,
  required bool permissionDenied,
}) {
  if (!serviceEnabled) {
    return const AddressPointDecision(
      AddressPointStatus.denied,
      'خدمة الموقع مقفولة في الموبايل. افتحها من الإعدادات، أو اكتب العنوان من البحث.',
      offerSearch: true,
      canSave: false,
    );
  }
  if (permissionDenied) {
    return const AddressPointDecision(
      AddressPointStatus.denied,
      'التطبيق مش مسموح له يقرأ موقعك. من غير الإذن ده مش هنقدر نحفظ مكان البيت بالظبط، وتقدر تكتبه من البحث.',
      offerSearch: true,
      canSave: false,
    );
  }
  if (!hasFix) {
    return const AddressPointDecision(
      AddressPointStatus.waiting,
      'بندور على إشارة GPS. استنى ثانية في الشارع، أو اكتب العنوان من البحث.',
      offerSearch: true,
      canSave: false,
    );
  }
  if (fixAge != null && fixAge > kFreshFix) {
    return AddressPointDecision(
      AddressPointStatus.waiting,
      'آخر قراءة للموقع من ${fixAge.inSeconds} ثانية، يعني مش مكانك دلوقتي. بنحدّثها، أو ظبط الدبوس بإيدك.',
      offerSearch: true,
    );
  }
  final accuracy = accuracyM;
  if (accuracy == null) {
    return const AddressPointDecision(
      AddressPointStatus.weak,
      'الموبايل مش بيقول دقة الموقع. اتأكد إن الدبوس على باب البيت.',
    );
  }
  if (accuracy <= kGoodAccuracyM) {
    return AddressPointDecision(
      AddressPointStatus.good,
      'موقعك اتحدد بدقة ${accuracy.round()} متر. ده المكان اللي الكابتن هيوصله.',
    );
  }
  if (accuracy <= kWeakAccuracyM) {
    return AddressPointDecision(
      AddressPointStatus.weak,
      'دقة الموقع ${accuracy.round()} متر. قف في الشارع شوية واستنى الدقة تتحسن، أو حرّك الدبوس على باب البيت.',
    );
  }
  return AddressPointDecision(
    AddressPointStatus.unusable,
    'الدقة ضعيفة (${accuracy.round()} متر) ومش كفاية لعنوان. اكتب العنوان من البحث وحدد الدبوس بنفسك.',
    offerSearch: true,
  );
}

/// The exact point, written out, so the customer can see it is a place and not
/// a neighbourhood: five decimals is about one metre.
String exactPointLabel(double lat, double lng) =>
    '${lat.toStringAsFixed(5)} , ${lng.toStringAsFixed(5)}';
