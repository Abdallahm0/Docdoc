import 'package:docdoc/core/helpers/dio_helper.dart';
import 'package:docdoc/data/all_doctors.dart';
import 'package:docdoc/data/doctor_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_http_adapter.dart';

void main() {
  group('DoctorModel.fromJson', () {
    test('maps every field, including nested city and specialization', () {
      final doctor = DoctorModel.fromJson(doctorJson(id: 5, name: 'Dr. Salma'));

      expect(doctor.id, 5);
      expect(doctor.name, 'Dr. Salma');
      expect(doctor.appointPrice, 250);
      expect(doctor.startTime, '09:00:00');
      expect(doctor.endTime, '17:00:00');
      expect(doctor.specialization?.name, 'Cardiology');
      expect(doctor.city?.name, 'Giza');
      expect(doctor.city?.governrate?.id, 2);
    });

    test('falls back to safe defaults when fields are missing', () {
      final doctor = DoctorModel.fromJson({});

      expect(doctor.id, 0);
      expect(doctor.name, '');
      expect(doctor.appointPrice, 0);
      expect(doctor.specialization, isNull);
      expect(doctor.city, isNull);
    });

    test('toJson followed by fromJson keeps the data unchanged', () {
      final original = DoctorModel.fromJson(doctorJson(id: 9));
      final copy = DoctorModel.fromJson(original.toJson());

      expect(copy.toJson(), original.toJson());
    });
  });

  group('API response models', () {
    test('ApiResponse keeps doctors grouped under their specialization', () {
      final response = ApiResponse.fromJson({
        'message': 'ok',
        'status': true,
        'code': 200,
        'data': [
          {
            'id': 1,
            'name': 'Cardiology',
            'doctors': [doctorJson(id: 1), doctorJson(id: 2)],
          },
          {
            'id': 2,
            'name': 'Dermatology',
            'doctors': [doctorJson(id: 3)],
          },
        ],
      });

      expect(response.status, isTrue);
      expect(response.data.length, 2);
      expect(response.data.first.doctors.length, 2);
      expect(response.data.last.doctors.single.id, 3);
    });

    test('ApiResponse handles a missing data list', () {
      final response = ApiResponse.fromJson({'message': 'empty'});

      expect(response.data, isEmpty);
      expect(response.status, isFalse);
      expect(response.code, 0);
    });

    test('DoctorsResponse returns an empty list when data is null', () {
      final response = DoctorsResponse.fromJson({'message': 'x', 'data': null});

      expect(response.data, isEmpty);
    });
  });

  group('DioHelper.formatAppointment', () {
    test('formats weekday, date and 12-hour time', () {
      final text = DioHelper.formatAppointment(DateTime(2026, 1, 5, 14, 30));

      expect(text, contains('Monday, January 5, 2026'));
      expect(text, contains('2:30'));
      expect(text, contains('PM'));
    });
  });
}
