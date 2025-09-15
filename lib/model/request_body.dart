class RequestBody {
  final Map<String, dynamic>? content;
  final String? contentType;
  final dynamic schema;

  RequestBody({this.content, this.contentType, this.schema});

  factory RequestBody.fromMap(Map<String, dynamic> m) {
    return RequestBody(
      content: m['content'] as Map<String, dynamic>?,
      contentType: m['consumes'] != null && (m['consumes'] as List).isNotEmpty
          ? m['consumes'][0]
          : 'application/json',
    );
  }

  RequestBody? getRequestBody(Map<String, dynamic> operation) {
    if (operation['parameters'] != null) {
      final bodyParam = (operation['parameters'] as List)
          .firstWhere(
            (p) => p['in'] == 'body' && p['schema'] != null,
        orElse: () => null,
      );

      if (bodyParam != null) {
        return RequestBody(
          contentType: (operation['consumes'] != null && (operation['consumes'] as List).isNotEmpty)
              ? operation['consumes'][0]
              : 'application/json',
          schema: bodyParam['schema'],
        );
      }
    }
    return null;
  }
}
