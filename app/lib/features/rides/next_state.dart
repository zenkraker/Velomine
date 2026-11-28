/// What the Next page knows: whether this device can record, which decides if there is anything to start.
class NextState {
  const NextState({this.canRecord = false});

  final bool canRecord;
}
