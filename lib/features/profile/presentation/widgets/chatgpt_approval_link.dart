/// Parses the app link shown on the Easy English OAuth approval page.
String? chatGptApprovalCode(Uri uri) {
  if (uri.scheme != 'easyenglish' ||
      uri.host != 'link' ||
      uri.path != '/chatgpt' ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort ||
      uri.hasFragment) {
    return null;
  }
  final Map<String, List<String>> parameters;
  try {
    parameters = uri.queryParametersAll;
  } on FormatException {
    return null;
  }
  final codes = parameters['code'];
  if (parameters.length != 1 || codes == null || codes.length != 1) {
    return null;
  }
  final code = codes.single;
  return RegExp(r'^[A-Za-z0-9_-]{24}$').hasMatch(code) ? code : null;
}
