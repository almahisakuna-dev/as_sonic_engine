class SonicUrlValidator {
 static Uri parse(String value) {final u=Uri.tryParse(value.trim());
  if(u==null || !u.hasScheme || !['http','https','file'].contains(u.scheme)) {
   throw FormatException('Unsupported audio URL.');
  } return u;
 }
}
