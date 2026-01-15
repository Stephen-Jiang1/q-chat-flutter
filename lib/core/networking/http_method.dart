enum HttpMethod { get, post, delete, put, patch }

extension HttpMethodX on HttpMethod {
  String get value {
    switch (this) {
      case HttpMethod.get:
        return 'GET';
      case HttpMethod.post:
        return 'POST';
      case HttpMethod.delete:
        return 'DELETE';
      case HttpMethod.put:
        return 'PUT';
      case HttpMethod.patch:
        return 'PATCH';
    }
  }
}
