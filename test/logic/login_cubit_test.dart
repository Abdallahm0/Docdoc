import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:docdoc/core/api/url.dart';
import 'package:docdoc/core/helpers/dio_helper.dart';
import 'package:docdoc/core/helpers/shared_prefs_helper.dart';
import 'package:docdoc/logic/login/cubit.dart';
import 'package:docdoc/logic/login/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_http_adapter.dart';

/// Builds an unsigned JWT; the app only decodes the payload (no verification).
String fakeJwt(Map<String, dynamic> payload) {
  String encode(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${encode({'alg': 'HS256', 'typ': 'JWT'})}.${encode(payload)}.sig';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHttpAdapter adapter;
  final prefs = SharedPrefsHelper();
  final token = fakeJwt({'sub': '42'});

  setUpAll(() async {
    await DioHelper.init(baseUrl: 'https://test.local/api');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    adapter = FakeHttpAdapter(
      (_) => jsonBody({
        'data': {'token': token, 'username': 'abdallah'},
      }),
    );
    DioHelper.dio.httpClientAdapter = adapter;
  });

  group('LoginCubit.login', () {
    blocTest<LoginCubit, LoginsStates>(
      'emits loading then success and stores token, user id and remember-me',
      build: () => LoginCubit(),
      act: (cubit) => cubit.login(
        email: 'a@b.com',
        password: 'secret123',
        rememberMe: true,
      ),
      expect: () => [
        isA<LoginsLoadingState>(),
        isA<LoginsSuccessState>(),
      ],
      verify: (_) async {
        expect(await prefs.getRegistrationToken(), token);
        expect(await prefs.getUserId(), 42);
        expect(await prefs.getRememberMe(), isTrue);
      },
    );

    blocTest<LoginCubit, LoginsStates>(
      'posts the email and password to the login endpoint',
      build: () => LoginCubit(),
      act: (cubit) => cubit.login(email: 'a@b.com', password: 'secret123'),
      verify: (_) {
        expect(adapter.lastRequest?.path, Url.loginUrl);
        expect(adapter.lastRequest?.method, 'POST');
        expect(adapter.lastRequest?.data,
            {'email': 'a@b.com', 'password': 'secret123'});
      },
    );

    blocTest<LoginCubit, LoginsStates>(
      'emits an error when the response contains no token',
      setUp: () {
        DioHelper.dio.httpClientAdapter =
            FakeHttpAdapter((_) => jsonBody({'data': {}}));
      },
      build: () => LoginCubit(),
      act: (cubit) => cubit.login(email: 'a@b.com', password: 'secret123'),
      expect: () => [
        isA<LoginsLoadingState>(),
        isA<LoginsErrorState>(),
      ],
      verify: (_) async => expect(await prefs.getRegistrationToken(), isNull),
    );

    blocTest<LoginCubit, LoginsStates>(
      'emits an error when the server rejects the credentials (401)',
      setUp: () {
        DioHelper.dio.httpClientAdapter = FakeHttpAdapter(
          (_) => jsonBody({'message': 'Invalid credentials'}, status: 401),
        );
      },
      build: () => LoginCubit(),
      act: (cubit) => cubit.login(email: 'a@b.com', password: 'wrong'),
      expect: () => [
        isA<LoginsLoadingState>(),
        isA<LoginsErrorState>(),
      ],
      verify: (_) async => expect(await prefs.getRegistrationToken(), isNull),
    );

    blocTest<LoginCubit, LoginsStates>(
      'emits an error state when the token is not a valid JWT',
      setUp: () {
        DioHelper.dio.httpClientAdapter = FakeHttpAdapter(
          (_) => jsonBody({
            'data': {'token': 'not-a-jwt'},
          }),
        );
      },
      build: () => LoginCubit(),
      act: (cubit) => cubit.login(email: 'a@b.com', password: 'secret123'),
      expect: () => [
        isA<LoginsLoadingState>(),
        isA<LoginsErrorState>(),
      ],
    );
  });

  group('LoginCubit session helpers', () {
    blocTest<LoginCubit, LoginsStates>(
      'logout clears the stored token',
      setUp: () =>
          SharedPreferences.setMockInitialValues({'registration_token': 'x'}),
      build: () => LoginCubit(),
      act: (cubit) => cubit.logout(),
      expect: () => [
        isA<LoginsLoadingState>(),
        isA<LoginsSuccessState>(),
      ],
      verify: (_) async => expect(await prefs.getRegistrationToken(), isNull),
    );

    test('isLoggedIn is false without a token and true with one', () async {
      final cubit = LoginCubit();
      expect(await cubit.isLoggedIn(), isFalse);

      await prefs.saveRegistrationToken('abc');
      expect(await cubit.isLoggedIn(), isTrue);
      await cubit.close();
    });
  });
}
