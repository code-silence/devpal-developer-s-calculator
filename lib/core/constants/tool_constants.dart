import 'package:flutter/material.dart';

class ToolItem {
  final String id;
  final String name;
  final String description;
  final String category;
  final IconData icon;
  final String route;

  const ToolItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    required this.route,
  });
}

class ToolConstants {
  static const List<ToolItem> tools = [
    ToolItem(
      id: 'json_formatter',
      name: 'JSON Formatter',
      description: 'Format, validate and minify JSON.',
      category: 'JSON',
      icon: Icons.data_object,
      route: '/tools/json',
    ),
    ToolItem(
      id: 'base64',
      name: 'Base64',
      description: 'Encode and decode Base64 text.',
      category: 'Encoding',
      icon: Icons.code,
      route: '/tools/base64',
    ),
    ToolItem(
      id: 'url_encoder',
      name: 'URL Encoder',
      description: 'Encode and decode URLs.',
      category: 'Encoding',
      icon: Icons.link,
      route: '/tools/url',
    ),
    ToolItem(
      id: 'uuid',
      name: 'UUID Generator',
      description: 'Generate unique UUIDs.',
      category: 'Generators',
      icon: Icons.fingerprint,
      route: '/tools/uuid',
    ),
    ToolItem(
      id: 'timestamp',
      name: 'Timestamp Converter',
      description: 'Convert Unix timestamps and dates.',
      category: 'Converters',
      icon: Icons.schedule,
      route: '/tools/timestamp',
    ),
    ToolItem(
      id: 'color_converter',
      name: 'Color Converter',
      description: 'Convert between color formats.',
      category: 'Converters',
      icon: Icons.palette,
      route: '/tools/color',
    ),
    ToolItem(
      id: 'hash',
      name: 'Hash Generator',
      description: 'Generate common cryptographic hashes.',
      category: 'Security',
      icon: Icons.tag,
      route: '/tools/hash',
    ),
    ToolItem(
      id: 'regex',
      name: 'Regex Tester',
      description: 'Test and inspect regular expressions.',
      category: 'Regex',
      icon: Icons.pattern,
      route: '/tools/regex',
    ),
    ToolItem(
      id: 'jwt',
      name: 'JWT Decoder',
      description: 'Decode JWT headers and payloads.',
      category: 'Security',
      icon: Icons.token,
      route: '/tools/jwt',
    ),
    ToolItem(
      id: 'number_base',
      name: 'Number Base Converter',
      description: 'Convert binary, decimal, octal and hexadecimal.',
      category: 'Converters',
      icon: Icons.calculate,
      route: '/tools/number-base',
    ),
    ToolItem(
      id: 'lorem_ipsum',
      name: 'Lorem Ipsum',
      description: 'Generate placeholder text.',
      category: 'Generators',
      icon: Icons.text_fields,
      route: '/tools/lorem-ipsum',
    ),
    ToolItem(
      id: 'qr_generator',
      name: 'QR Generator',
      description: 'Generate QR codes from text or URLs.',
      category: 'QR',
      icon: Icons.qr_code_2_rounded,
      route: '/tools/qr',
    ),
    ToolItem(
      id: 'qr_scanner',
      name: 'QR Scanner',
      description: 'Scan QR codes using your device camera.',
      category: 'Scanner',
      icon: Icons.qr_code_scanner_rounded,
      route: '/tools/qr-scanner',
    ),
    ToolItem(
      id: 'diff_checker',
      name: 'Diff Checker',
      description: 'Compare two texts or code snippets.',
      category: 'Developer',
      icon: Icons.compare_arrows_rounded,
      route: '/tools/diff',
    ),
    ToolItem(
      id: 'snippet_manager',
      name: 'Snippet Manager',
      description: 'Save, organize and reuse your code snippets.',
      category: 'Developer',
      icon: Icons.snippet_folder_rounded,
      route: '/tools/snippets',
    ),
  ];
}
