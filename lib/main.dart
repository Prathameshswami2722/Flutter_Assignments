import 'service_controller.dart';

void main() async {
  final controller = ServiceController();
  await controller.runAllScenarios();
}
