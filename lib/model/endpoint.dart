import 'package:microfox_doc/model/parameter.dart';
import 'package:microfox_doc/model/request_body.dart';

class Endpoint {
  final List<String> tags;
  final String path;
  final String method;
  final String operationId;
  final String summary;
  final String description;
  final List<Parameter> parameters;
  final RequestBody? requestBody;
  final Map<String, dynamic>? responses;

  Endpoint({
    required this.tags,
    required this.path,
    required this.method,
    required this.operationId,
    required this.summary,
    required this.description,
    required this.parameters,
    this.requestBody,
    this.responses,
  });
}
