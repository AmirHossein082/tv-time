extension PersianDigits on String {
  String get fa {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    var result = this;
    for (var i = 0; i < 10; i++) {
      result = result.replaceAll(english[i], persian[i]);
    }
    return result;
  }

  String get en {
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var result = this;
    for (var i = 0; i < 10; i++) {
      result = result
          .replaceAll(persian[i], '$i')
          .replaceAll(arabic[i], '$i');
    }
    return result;
  }
}

extension PersianNum on num {
  String get fa => toString().fa;

  String faFixed([int fractionDigits = 0]) =>
      toStringAsFixed(fractionDigits).fa;
}

String faText(Object? value) => '${value ?? ''}'.fa;
