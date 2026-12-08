/// Fallback classifier for platforms where `dart:io` is unavailable (e.g. Web).
bool isNetworkIoException(Object error) => false;
