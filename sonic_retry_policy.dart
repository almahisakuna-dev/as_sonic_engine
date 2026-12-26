import 'dart:async';
class SonicRetryPolicy {
 const SonicRetryPolicy({this.maxRetries=2,this.delay=const Duration(milliseconds:700)});
 final int maxRetries; final Duration delay;
 Future<T> run<T>(Future<T> Function() action) async {
  Object? last;
  for(var i=0;i<=maxRetries.clamp(0, 10);i++){try{return await action();}catch(e){last=e;if(i<maxRetries)await Future.delayed(delay);}}
  throw last!;
 }
}
