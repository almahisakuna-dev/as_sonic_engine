import 'package:flutter/foundation.dart';
class SonicLogger { const SonicLogger(); void info(Object m)=>debugPrint('[AS Sonic] $m');
 void error(Object m,[StackTrace? s]){debugPrint('[AS Sonic ERROR] $m');if(s!=null)debugPrintStack(stackTrace:s);} }
