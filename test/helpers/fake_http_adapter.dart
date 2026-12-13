import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Replaces Dio's network layer so cubit tests never hit the real backend.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  /// The last request that went through Dio (null if nothing was sent).
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Object data, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Map<String, dynamic> doctorJson({int id = 1, String name = 'Dr. Test'}) => {
      'id': id,
      'name': name,
      'email': 'dr$id@example.com',
      'phone': '01000000000',
      'photo': '',
      'gender': 'female',
      'address': '1 Nile St',
      'description': 'Experienced doctor',
      'degree': 'MD',
      'specialization': {'id': 3, 'name': 'Cardiology'},
      'city': {
        'id': 7,
        'name': 'Giza',
        'governrate': {'id': 2, 'name': 'Giza Governorate'},
      },
      'appoint_price': 250,
      'start_time': '09:00:00',
      'end_time': '17:00:00',
    };
