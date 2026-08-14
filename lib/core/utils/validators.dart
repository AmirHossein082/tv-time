class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'ایمیل الزامی است.';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'فرمت ایمیل معتبر نیست.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'رمز عبور الزامی است.';
    }
    if (value.length < 6) {
      return 'رمز عبور باید حداقل ۶ کاراکتر باشد.';
    }
    return null;
  }

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label الزامی است.';
    }
    return null;
  }
}
