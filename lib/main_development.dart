import 'package:memorama/app/app.dart';
import 'package:memorama/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
