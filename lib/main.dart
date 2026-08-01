import 'package:green_warrior_app/app/config/app_config.dart';
import 'package:green_warrior_app/app/config/app_environment.dart';
import 'package:green_warrior_app/bootstrap.dart';

Future<void> main() {
  return bootstrap(
    AppConfig.fromEnvironment(defaultEnvironment: AppEnvironment.development),
  );
}
