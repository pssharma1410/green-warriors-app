import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/repositories/stock_exchange_repository.dart';

final stockExchangeRepositoryProvider = Provider<StockExchangeRepository>((
  ref,
) {
  throw StateError(
    'StockExchangeRepository must be overridden by the app shell.',
  );
});
