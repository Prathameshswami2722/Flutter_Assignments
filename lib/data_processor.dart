/// Generic transformation function demonstrating generic higher-order functions
List<R> transformItems<T, R>(List<T> source, R Function(T) mapping) {
  List<R> results = [];
  for (var item in source) {
    results.add(mapping(item));
  }
  return results;
}

/// Logger factory demonstrating stateful closures
void Function(String) createLogTracker({String tag = 'APP_LOG'}) {
  int counter = 0;
  return (String msg) {
    counter++;
    print('  [$tag #$counter] $msg');
  };
}
