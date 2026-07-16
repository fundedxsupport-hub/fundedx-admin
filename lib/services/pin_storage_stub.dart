final Map<String, String> _storage = {};

String? readPin(String key) {
  return _storage[key];
}

void savePin(String key, String pin) {
  _storage[key] = pin;
}
