import 'package:flutter/material.dart';
import 'package:microfox_doc/component/side_menu.dart';
import 'package:microfox_doc/page/content/info_content.dart';

class ApiPage extends StatefulWidget {
  const ApiPage({super.key});

  @override
  State<ApiPage> createState() => _ApiPageState();
}

class _ApiPageState extends State<ApiPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SideMenu(),
          Expanded(child: InfoContent()),
        ],
      ),
    );
  }
}
