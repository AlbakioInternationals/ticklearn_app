import 'package:flutter_riverpod/flutter_riverpod.dart';

final loginErrorProvider = StateProvider.autoDispose<String?>((ref) => null);
final loginLoadingProvider = StateProvider.autoDispose<bool>((ref) => false);