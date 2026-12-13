import 'package:bloc_test/bloc_test.dart';
import 'package:docdoc/core/api/url.dart';
import 'package:docdoc/core/helpers/dio_helper.dart';
import 'package:docdoc/data/doctor_model.dart';
import 'package:docdoc/logic/all_doctors/cubit.dart';
import 'package:docdoc/logic/all_doctors/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_http_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHttpAdapter adapter;

  setUpAll(() async {
    await DioHelper.init(baseUrl: 'https://test.local/api');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({'auth_token': 'abc123'});
    adapter = FakeHttpAdapter(
      (_) => jsonBody({
        'message': 'ok',
        'data': [doctorJson(id: 1), doctorJson(id: 2)],
      }),
    );
    DioHelper.dio.httpClientAdapter = adapter;
  });

  group('AllDoctorsHomeCubit.getDoctors', () {
    blocTest<AllDoctorsHomeCubit, AllDoctorsState>(
      'emits loading then success with the doctors returned by the API',
      build: () => AllDoctorsHomeCubit(),
      act: (cubit) => cubit.getDoctors(),
      expect: () => [
        isA<AllDoctorsLoadingState>(),
        isA<AllDoctorsSuccessState>()
            .having((s) => s.doctors.length, 'doctor count', 2),
      ],
    );

    blocTest<AllDoctorsHomeCubit, AllDoctorsState>(
      'sends the stored token as a Bearer header to the doctors endpoint',
      build: () => AllDoctorsHomeCubit(),
      act: (cubit) => cubit.getDoctors(),
      verify: (_) {
        expect(adapter.lastRequest?.path, Url.doctorUrl);
        expect(adapter.lastRequest?.headers['Authorization'], 'Bearer abc123');
      },
    );

    blocTest<AllDoctorsHomeCubit, AllDoctorsState>(
      'emits an error and sends no request when the user has no token',
      setUp: () => SharedPreferences.setMockInitialValues({}),
      build: () => AllDoctorsHomeCubit(),
      act: (cubit) => cubit.getDoctors(),
      expect: () => [
        isA<AllDoctorsLoadingState>(),
        isA<AllDoctorsErrorState>(),
      ],
      verify: (_) => expect(adapter.lastRequest, isNull),
    );

    blocTest<AllDoctorsHomeCubit, AllDoctorsState>(
      'emits an error state when the server responds with 500',
      setUp: () {
        DioHelper.dio.httpClientAdapter =
            FakeHttpAdapter((_) => jsonBody({'message': 'boom'}, status: 500));
      },
      build: () => AllDoctorsHomeCubit(),
      act: (cubit) => cubit.getDoctors(),
      expect: () => [
        isA<AllDoctorsLoadingState>(),
        isA<AllDoctorsErrorState>(),
      ],
    );

    blocTest<AllDoctorsHomeCubit, AllDoctorsState>(
      'does not call the API again when doctors are already loaded',
      build: () => AllDoctorsHomeCubit()
        ..allDoctors.add(DoctorModel.fromJson(doctorJson())),
      seed: () => AllDoctorsSuccessState([DoctorModel.fromJson(doctorJson())]),
      act: (cubit) => cubit.getDoctors(),
      expect: () => <Matcher>[],
      verify: (_) => expect(adapter.lastRequest, isNull),
    );
  });
}
