import 'package:flutter_riverpod/flutter_riverpod.dart';

final signUpErrorProvider = StateProvider.autoDispose<String?>((ref) => null);
final signUpLoadingProvider = StateProvider.autoDispose<bool>((ref) => false);
final signUpSuccessful = StateProvider.autoDispose<String?>((ref) => null);
