
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:microfox_doc/component/key_value.dart';
import 'package:microfox_doc/controller/swagger_controller.dart';
import 'package:microfox_doc/model/endpoint.dart';
import 'package:microfox_doc/model/parameter.dart';

class InfoContent extends StatefulWidget {
  const InfoContent({super.key});

  @override
  State<InfoContent> createState() => _InfoContentState();
}

class _InfoContentState extends State<InfoContent> {
  final swaggerController = Get.find<SwaggerController>();
  final TextEditingController _jsonController = TextEditingController();
  final Map<String, TextEditingController> _paramControllers = {};
  String responseBody = '';
  int responseStatus = 0;
  Map<String, String> responseHeaders = {};

  @override
  void dispose() {
    _jsonController.dispose();
    _paramControllers.forEach((k, c) => c.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Obx(() {
        final endpoint = swaggerController.selectedEndpoint.value;

        // ---------- IF NO ENDPOINT SELECTED: show API info ----------
        if (endpoint == null) {
          final info = swaggerController.apiInfo.value;
          if (info == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(info.title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    Text(info.version, style: const TextStyle(fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 22),
                KeyValue(k: 'Email', v: info.contacts['email'] ?? ''),
                const SizedBox(height: 8),
                KeyValue(k: 'License', v: info.licence['url'] ?? ''),
                const SizedBox(height: 8),
                KeyValue(k: 'Terms Of Service', v: info.termsOfService ?? ''),
                const SizedBox(height: 8),
                Expanded(
                  child: MarkdownWidget(
                    data: info.description,
                    config: MarkdownConfig(
                      configs: [
                        PConfig(
                          textStyle: const TextStyle(fontSize: 14, color: Colors.grey, fontFamily: 'Roboto'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // ---------- IF ENDPOINT SELECTED: show Try It Now ----------
        // Initialize controllers for path/query/header
        for (var param in endpoint.parameters) {
          if (!_paramControllers.containsKey(param.name)) {
            _paramControllers[param.name] = TextEditingController();
          }
        }

        // Pre-fill JSON body from schema if empty
        if (_jsonController.text.isEmpty && endpoint.requestBody?.schema != null) {
          _jsonController.text = _generateJsonFromSchema(endpoint.requestBody!.schema);
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMethodAndPath(endpoint),
              if (endpoint.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(endpoint.description, style: const TextStyle(color: Colors.grey)),
                ),
              const SizedBox(height: 16),
              _buildParameterInputs(endpoint, isDark),
              const SizedBox(height: 12),
              _buildJsonRequestSection(isDark),
              const SizedBox(height: 12),
              _buildTryItNowButton(endpoint),
              if (responseStatus != 0) _buildResponseSection(),
            ],
          ),
        );
      }),
    );
  }

  // ---------- All the Try-It-Now Widgets and Logic ----------
  Widget _buildMethodAndPath(Endpoint endpoint) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _methodColor(endpoint.method),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(endpoint.method.toUpperCase(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade800,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey.shade700),
            ),
            child: Text(endpoint.path, style: const TextStyle(fontFamily: 'Courier', fontSize: 14)),
          ),
        ),
      ],
    );
  }

  Widget _buildParameterInputs(Endpoint endpoint, bool isDark) {
    final pathParams = endpoint.parameters.where((p) => p.location == 'path').toList();
    final queryParams = endpoint.parameters.where((p) => p.location == 'query').toList();
    final headerParams = endpoint.parameters.where((p) => p.location == 'header').toList();

    List<Widget> inputs = [];

    void buildParamField(String label, List<Parameter> params) {
      for (var param in params) {
        inputs.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: TextField(
            controller: _paramControllers[param.name],
            style: TextStyle(color: isDark ? Colors.white : Colors.black),
            decoration: InputDecoration(
              labelText: '$label: ${param.name} (${param.type ?? "string"})',
              hintText: param.description ?? '',
              filled: true,
              fillColor: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ));
      }
    }

    if (pathParams.isNotEmpty) buildParamField("Path", pathParams);
    if (queryParams.isNotEmpty) buildParamField("Query", queryParams);
    if (headerParams.isNotEmpty) buildParamField("Header", headerParams);

    return Column(children: inputs);
  }

  Widget _buildJsonRequestSection(bool isDark) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Request Body (JSON)",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
              ),
              child: TextField(
                controller: _jsonController,
                maxLines: 12,
                style: TextStyle(
                    fontFamily: 'Courier', fontSize: 14, color: isDark ? Colors.white : Colors.black),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(8),
                  hintText: '{"key": "value"}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTryItNowButton(Endpoint endpoint) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        backgroundColor: Colors.deepPurpleAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: const Icon(Icons.send),
      label: const Text("Try it now", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      onPressed: () => _sendRequest(endpoint),
    );
  }

  Widget _buildResponseSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Row(
          children: [
            const Text("Response: ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor(responseStatus),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(responseStatus.toString(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        children: [
          if (responseHeaders.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Headers:", style: TextStyle(fontWeight: FontWeight.bold)),
                  ...responseHeaders.entries.map((e) => Text("${e.key}: ${e.value}")),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Body:", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  color: Colors.grey.shade900,
                  padding: const EdgeInsets.all(8),
                  child: HighlightView(
                    responseBody.isEmpty ? '{}' : responseBody,
                    language: 'json',
                    theme: atomOneDarkTheme,
                    padding: const EdgeInsets.all(8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _methodColor(String method) {
    switch (method.toUpperCase()) {
      case 'GET':
        return Colors.green;
      case 'POST':
        return Colors.blue;
      case 'PUT':
        return Colors.orange;
      case 'DELETE':
        return Colors.red;
      case 'PATCH':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _statusColor(int status) {
    if (status >= 200 && status < 300) return Colors.green;
    if (status >= 400 && status < 500) return Colors.orange;
    if (status >= 500) return Colors.red;
    return Colors.grey;
  }

  String _generateJsonFromSchema(Map<String, dynamic> schema) {
    if (schema.containsKey(r'$ref')) {
      final ref = schema[r'$ref'] as String;
      final key = ref.split('/').last;
      final defSchema = swaggerController.apiInfo.value?.definitions[key];
      if (defSchema != null) return _generateJsonFromSchema(defSchema);
      return '{}';
    }

    if (schema.containsKey('type')) {
      switch (schema['type']) {
        case 'object':
          Map<String, dynamic> obj = {};
          if (schema.containsKey('properties')) {
            schema['properties'].forEach((key, value) {
              obj[key] = jsonDecode(_generateJsonFromSchema(value));
            });
          }
          return jsonEncode(obj);
        case 'array':
          if (schema.containsKey('items')) {
            return jsonEncode([jsonDecode(_generateJsonFromSchema(schema['items']))]);
          }
          return '[]';
        case 'string':
          return '""';
        case 'integer':
        case 'number':
          return 0.toString();
        case 'boolean':
          return 'false';
        default:
          return 'null';
      }
    }

    return '{}';
  }

  Future<void> _sendRequest(Endpoint endpoint) async {
    var url = endpoint.path;

    for (var param in endpoint.parameters.where((p) => p.location == 'path')) {
      url = url.replaceAll('{${param.name}}', _paramControllers[param.name]?.text ?? '');
    }

    final queryParams = endpoint.parameters
        .where((p) => p.location == 'query')
        .map((p) => '${Uri.encodeComponent(p.name)}=${Uri.encodeComponent(_paramControllers[p.name]?.text ?? '')}')
        .join('&');
    if (queryParams.isNotEmpty) url += '?$queryParams';

    final headers = <String, String>{};
    for (var param in endpoint.parameters.where((p) => p.location == 'header')) {
      headers[param.name] = _paramControllers[param.name]?.text ?? '';
    }
    headers['Content-Type'] = 'application/json';

    dynamic body;
    if (_jsonController.text.isNotEmpty) body = _jsonController.text;

    try {
      late http.Response response;
      switch (endpoint.method.toUpperCase()) {
        case 'GET':
          response = await http.get(Uri.parse(url), headers: headers);
          break;
        case 'POST':
          response = await http.post(Uri.parse(url), headers: headers, body: body);
          break;
        case 'PUT':
          response = await http.put(Uri.parse(url), headers: headers, body: body);
          break;
        case 'DELETE':
          response = await http.delete(Uri.parse(url), headers: headers);
          break;
        default:
          throw Exception('Unsupported method: ${endpoint.method}');
      }

      setState(() {
        responseStatus = response.statusCode;
        responseBody = response.body;
        responseHeaders = response.headers;
      });
    } catch (e) {
      setState(() {
        responseStatus = 0;
        responseBody = 'Error: $e';
        responseHeaders = {};
      });
    }
  }
}
