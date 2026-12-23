import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ContactMessage {
  const ContactMessage({
    required this.name,
    required this.email,
    required this.message,
    this.website = '',
  });

  final String name;
  final String email;
  final String message;
  final String website;
}

abstract class ContactSender {
  Future<void> send(ContactMessage message);
}

class ContactSendException implements Exception {
  const ContactSendException(this.message);
  final String message;
}

class HttpContactSender implements ContactSender {
  const HttpContactSender({
    this.endpoint = const String.fromEnvironment('CONTACT_API_URL'),
    this.client,
  });

  final String endpoint;
  final http.Client? client;

  @override
  Future<void> send(ContactMessage message) async {
    final uri = Uri.tryParse(endpoint);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const ContactSendException(
        'Direct delivery is not configured yet. Please use the Email contact link.',
      );
    }

    try {
      final body = jsonEncode({
        'name': message.name,
        'email': message.email,
        'message': message.message,
        'website': message.website,
      });
      final response =
          await (client?.post(
                    uri,
                    headers: const {'Content-Type': 'application/json'},
                    body: body,
                  ) ??
                  http.post(
                    uri,
                    headers: const {'Content-Type': 'application/json'},
                    body: body,
                  ))
              .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) return;
      if (response.statusCode == 429) {
        throw const ContactSendException(
          'Too many messages right now. Please try again in a minute.',
        );
      }
      if (response.statusCode == 400 || response.statusCode == 413) {
        throw const ContactSendException(
          'Please check the form details and try again.',
        );
      }
      throw const ContactSendException(
        'Message could not be sent. Please try again shortly.',
      );
    } on ContactSendException {
      rethrow;
    } on TimeoutException {
      throw const ContactSendException(
        'The request timed out. Please try again.',
      );
    } catch (_) {
      throw const ContactSendException(
        'Could not reach the message service. Please try again.',
      );
    }
  }
}
