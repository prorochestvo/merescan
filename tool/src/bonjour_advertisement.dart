/// Builds argument-vector values for a fake scanner Bonjour advertisement.
///
/// With [secure] it advertises the HTTPS service type `_uscans._tcp`.
List<String> bonjourAdvertisementArguments(
  String name,
  int port, {
  bool secure = false,
}) {
  if (name.trim().isEmpty) throw ArgumentError.value(name, 'name');
  if (port < 1 || port > 65535) {
    throw RangeError.range(port, 1, 65535, 'port');
  }
  return [
    '-R',
    name,
    secure ? '_uscans._tcp' : '_uscan._tcp',
    'local.',
    '$port',
  ];
}
