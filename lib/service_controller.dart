import 'api_response.dart';
import 'data_processor.dart';
import 'network_service.dart';
import 'user_account.dart';

class ServiceController {
  final NetworkService networkService;

  ServiceController({NetworkService? service})
      : networkService = service ?? NetworkService(latencyMs: 300);

  Future<void> runAllScenarios() async {
    final logger = createLogTracker(tag: 'ASYNC_RUNNER');

    print('================================================================');
    print('  🚀 DART ASYNC, FUTURE & NULL SAFETY DEMO (ASSIGNMENT 2)');
    print('================================================================\n');

    // SCENARIO 1: Complete Profile Fetch
    print('>>> SCENARIO 1: Fetching Complete User Account (ID: 101) <<<');
    logger('Fetching Account #101...');
    ApiResponse<UserAccount> res1 = await networkService.fetchUserAccount(101);
    _displayAccountResult(res1);

    await Future.delayed(const Duration(milliseconds: 200));

    // SCENARIO 2: Partial Profile with Null Values
    print(
        '\n>>> SCENARIO 2: Fetching Partial Profile with Null Fields (ID: 102) <<<');
    logger('Fetching Account #102...');
    ApiResponse<UserAccount> res2 = await networkService.fetchUserAccount(102);
    _displayAccountResult(res2);

    await Future.delayed(const Duration(milliseconds: 200));

    // SCENARIO 3: Non-Existent User (404 Not Found)
    print(
        '\n>>> SCENARIO 3: Fetching Non-Existent Account (ID: 404 / Not Found) <<<');
    logger('Fetching Account #404...');
    ApiResponse<UserAccount> res3 = await networkService.fetchUserAccount(404);
    _displayAccountResult(res3);

    await Future.delayed(const Duration(milliseconds: 200));

    // SCENARIO 4: Server Error 500 (Exception Handling)
    print(
        '\n>>> SCENARIO 4: Server Error Simulation (ID: 500 / Exception) <<<');
    logger('Fetching Account #500...');
    ApiResponse<UserAccount> res4 = await networkService.fetchUserAccount(500);
    _displayAccountResult(res4);

    await Future.delayed(const Duration(milliseconds: 200));

    // SCENARIO 5: Batch Processing & Generic Transformation
    print(
        '\n>>> SCENARIO 5: Batch Async Fetching & Generic Transformation <<<');
    logger('Fetching Cloud Services catalog...');
    ApiResponse<List<Map<String, dynamic>>> serviceRes =
        await networkService.fetchServicesList();

    switch (serviceRes) {
      case ApiSuccess(:final data):
        print(
            '  [SUCCESS] Received ${data.length} services. Applying generic transform:');
        List<String> formatted = transformItems<Map<String, dynamic>, String>(
          data,
          (item) {
            String name = (item['name'] as String?) ?? 'Unnamed Service';
            double rate = (item['rate'] as num?)?.toDouble() ?? 0.0;
            bool active = (item['active'] as bool?) ?? false;
            String status = active ? 'ONLINE' : 'MAINTENANCE';
            return '• $name - \$${rate.toStringAsFixed(2)}/mo [$status]';
          },
        );

        for (var line in formatted) {
          print('    $line');
        }

        // Null-coalescing assignment ??=
        String? defaultBilling;
        defaultBilling ??= 'Monthly Auto-Renew';
        print('  Billing Policy (via ??= assignment): $defaultBilling');

      case ApiFailure(:final errorMessage):
        print('  [ERROR] Services fetch failed: $errorMessage');

      case ApiNotFound(:final message):
        print('  [NOT FOUND] $message');
    }

    print('\n================================================================');
    print('  ✅ ALL DEMONSTRATION SCENARIOS COMPLETED SUCCESSFULLY');
    print('================================================================');
  }

  void _displayAccountResult(ApiResponse<UserAccount> result) {
    switch (result) {
      case ApiSuccess(:final data, :final statusCode):
        print(
            '  [STATUS: $statusCode OK] Account data fetched & parsed safely:');
        data.printSummary();

      case ApiNotFound(:final message):
        print('  [STATUS: 404 NOT FOUND] $message');

      case ApiFailure(:final errorMessage, :final statusCode):
        print('  [STATUS: ${statusCode ?? "ERROR"}] Error Handled Gracefully:');
        print('  Details: $errorMessage');
    }
  }
}
