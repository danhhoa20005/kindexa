import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/nutrition/data/mappers/nutrition_mapper.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/parent_home/data/mappers/parent_home_mapper.dart';

void main() {
  group('NutritionMapper', () {
    test('map thực đơn đầy đủ hỗ trợ cả items[] và dishName đơn, sắp xếp thứ tự ngày và allergyWarnings', () {
      final menu = NutritionMapper.weeklyMenu({
        '_id': 'm1',
        'classroomId': {'_id': 'c1', 'name': 'Mầm 1'},
        'className': 'Lớp Mầm 1',
        'weekNumber': 47,
        'startDate': '2026-11-16T00:00:00.000Z',
        'endDate': '2026-11-22T00:00:00.000Z',
        'status': 'published',
        'dietaryType': 'allergy_adjusted',
        'allergyWarnings': [
          {
            'studentId': 's1',
            'studentName': 'Bé An',
            'allergenMatched': 'fish',
            'dishName': 'Cá hồi sốt cam',
            'dayOfWeek': 'monday',
            'mealType': 'lunch',
            'resolved': false,
          },
        ],
        'days': [
          {
            'dayOfWeek': 'wednesday',
            'breakfast': {'dishName': 'Phở gà', 'calories': 250},
            'lunch': {
              'mainDish': {'dishName': 'Thịt kho trứng'},
              'soupDish': {'dishName': 'Canh cải'},
            },
            'totalCalories': 600,
          },
          {
            'dayOfWeek': 'monday',
            'date': '2026-11-16T00:00:00.000Z',
            'breakfast': {
              'dishName': 'Cháo thịt',
              'items': [
                {'dishName': 'Cháo thịt bằm'},
                {'dishName': 'Sữa hạt'},
              ],
            },
            'morningSnack': {'dishName': 'Chuối tiêu'},
            'lunch': {
              'mainDishes': [
                {'dishName': 'Cá hồi sốt cam'},
              ],
              'stirFryDishes': [
                {'dishName': 'Su su xào'},
              ],
              'soupDishes': [
                {'dishName': 'Canh bí đỏ'},
              ],
              'desserts': [
                {'dishName': 'Cam tươi'},
              ],
            },
            'afternoonSnack': {
              'items': [
                {'dishName': 'Sữa chua'},
              ],
            },
            'totalCalories': 920,
          },
        ],
      });

      expect(menu.id, 'm1');
      expect(menu.classroomId, 'c1');
      expect(menu.allergyWarnings, hasLength(1));
      expect(menu.allergyWarnings.single.studentName, 'Bé An');
      expect(menu.allergyWarnings.single.allergenMatched, 'fish');
      expect(menu.allergyWarnings.single.dishName, 'Cá hồi sốt cam');
      expect(menu.allergyWarnings.single.dayOfWeek, 'monday');
      expect(menu.allergyWarnings.single.mealType, 'lunch');
      expect(menu.days.length, 2);
      expect(menu.days.first.dayOfWeek, 'monday');
      expect(menu.days.first.breakfast.dishes, ['Cháo thịt bằm', 'Sữa hạt']);
      expect(menu.days.first.morningSnack.dishes, ['Chuối tiêu']);
      expect(menu.days.first.lunch.mainDishes, ['Cá hồi sốt cam']);
      expect(menu.days.first.lunch.stirFryDishes, ['Su su xào']);
      expect(menu.days.first.lunch.soupDishes, ['Canh bí đỏ']);
      expect(menu.days.first.lunch.desserts, ['Cam tươi']);
      expect(menu.days.first.afternoonSnack.dishes, ['Sữa chua']);
      expect(menu.days.first.totalCalories, 920);
      expect(menu.days.last.dayOfWeek, 'wednesday');
      expect(menu.days.last.breakfast.dishes, ['Phở gà']);
      expect(menu.days.last.lunch.mainDishes, ['Thịt kho trứng']);
    });

    test('map phòng thủ khi days rỗng hoặc trường null', () {
      final menu = NutritionMapper.weeklyMenu({
        '_id': 'm2',
        'classroomId': 'c2',
        'className': 'Lớp Chồi 1',
        'days': null,
      });
      expect(menu.id, 'm2');
      expect(menu.days, isEmpty);
      expect(menu.status, '');
      expect(menu.isPublished, isFalse);
    });

    test('map cảnh báo dị ứng lớp từ response top-level', () {
      final alerts = NutritionMapper.dietaryAlerts({
        'success': true,
        'classroomName': 'Lớp Mầm 1',
        'count': 1,
        'blockedAllergens': ['shrimp', 'peanut'],
        'data': [
          {
            'studentId': 's1',
            'studentName': 'Bé A',
            'allergies': [
              {'allergen': 'Tôm', 'severity': 'severe', 'note': 'Nổi mẩn'},
            ],
            'medicalReviewRequired': true,
            'medicalNote': 'Hạn chế đường',
          },
        ],
      });

      expect(alerts.classroomName, 'Lớp Mầm 1');
      expect(alerts.count, 1);
      expect(alerts.blockedAllergens, ['shrimp', 'peanut']);
      expect(alerts.alerts.single.studentName, 'Bé A');
      expect(alerts.alerts.single.allergies.single.severity, 'severe');
      expect(alerts.alerts.single.medicalReviewRequired, isTrue);
    });

    test('map danh sách nhận suất ăn trong ngày kèm mảng history[] và plannedClassServings', () {
      final records = NutritionMapper.mealServings({
        'success': true,
        'data': [
          {
            '_id': 'ms-1',
            'dateKey': '2026-11-30',
            'classroomId': {'_id': 'c1', 'name': 'Mầm 1'},
            'plannedAtCook': 25,
            'cookedCount': 25,
            'deliveredCount': 24,
            'deliveredAt': '2026-11-30T04:00:00.000Z',
            'receivedCount': null,
            'receivedAt': null,
            'history': [
              {'action': 'cooked', 'count': 25, 'note': '', 'at': '2026-11-30T03:30:00.000Z'},
              {'action': 'delivered', 'count': 24, 'note': 'Vắng 1 bé', 'at': '2026-11-30T04:00:00.000Z'},
            ],
          },
          {
            '_id': 'ms-2',
            'dateKey': '2026-11-30',
            'classroomId': 'c2',
            'plannedAtCook': 20,
            'cookedCount': 20,
            'deliveredCount': 20,
            'deliveredAt': '2026-11-30T04:00:00.000Z',
            'receivedCount': 20,
            'receivedAt': '2026-11-30T04:15:00.000Z',
          },
        ],
      });

      expect(records, hasLength(2));
      expect(records.first.classroomId, 'c1');
      expect(records.first.isDelivered, isTrue);
      expect(records.first.isReceived, isFalse);
      expect(records.first.canConfirmReceived, isTrue);
      expect(records.first.history, hasLength(2));
      expect(records.first.history.first.action, 'cooked');
      expect(records.first.history.last.action, 'delivered');
      expect(records.first.history.last.note, 'Vắng 1 bé');
      expect(records.last.classroomId, 'c2');
      expect(records.last.isDelivered, isTrue);
      expect(records.last.isReceived, isTrue);
      expect(records.last.canConfirmReceived, isFalse);
      expect(records.last.receivedCount, 20);

      final planned = NutritionMapper.plannedClassServings({
        'success': true,
        'data': {
          'dateKey': '2026-11-30',
          'classBreakdown': [
            {'classroomId': 'c1', 'recommendedServings': 24},
            {'classroomId': 'c2', 'recommendedServings': 19},
          ],
        },
      }, classroomId: 'c2');
      expect(planned, 19);
    });

    test(
      'STT 32.4 & 94 + C-01: ParentHomeMapper.todayMenu chặn cứng status chưa published/rỗng và khác classroomId',
      () {
        final monday = DateTime(2026, 11, 30);
        for (final unpublished in const ['', '   ', 'draft', 'pending_approval', 'returned', 'archived']) {
          final result = ParentHomeMapper.todayMenu(
            [
              {
                '_id': 'm-$unpublished',
                'classroomId': 'c1',
                'startDate': '2026-11-30T00:00:00.000Z',
                'endDate': '2026-12-06T00:00:00.000Z',
                'status': unpublished,
                'days': [
                  {
                    'dayOfWeek': 'monday',
                    'breakfast': {'dishName': 'Cháo gà'},
                  },
                ],
              },
            ],
            classroomId: 'c1',
            today: monday,
          );
          expect(result, isNull, reason: 'Phụ huynh không được thấy thực đơn status="$unpublished"');
        }

        // Khác classroomId của bé -> trả null, tuyệt đối không rò rỉ thực đơn của lớp anh/chị/em khác.
        final crossClass = ParentHomeMapper.todayMenu(
          [
            {
              '_id': 'm-sibling',
              'classroomId': 'c2',
              'startDate': '2026-11-30T00:00:00.000Z',
              'endDate': '2026-12-06T00:00:00.000Z',
              'status': 'published',
              'days': [
                {
                  'dayOfWeek': 'monday',
                  'breakfast': {'dishName': 'Cháo tôm'},
                },
              ],
            },
          ],
          classroomId: 'c1',
          today: monday,
        );
        expect(crossClass, isNull);
      },
    );

    test('C-09: AllergenMatcher khớp đúng từ thật và triệt tiêu dương tính giả từ ngắn tiếng Việt', () {
      const childAllergies = [
        StudentAllergyItem(allergen: 'shrimp'),
        StudentAllergyItem(allergen: 'Cá'),
        StudentAllergyItem(allergen: 'Mè'),
        StudentAllergyItem(allergen: 'mollusc'),
        StudentAllergyItem(allergen: 'tree_nut'),
      ];
      expect(AllergenMatcher.matchedAllergens('Cháo tôm thịt bằm', childAllergies), ['shrimp']);
      expect(AllergenMatcher.matchedAllergens('Cá hồi áp chảo', childAllergies), ['Cá']);
      expect(AllergenMatcher.matchedAllergens('Bún chả cá thu', childAllergies), ['Cá']);
      expect(AllergenMatcher.matchedAllergens('Chè mè đen', childAllergies), ['Mè']);
      expect(AllergenMatcher.matchedAllergens('Bánh vừng giòn', childAllergies), ['Mè']);
      expect(AllergenMatcher.matchedAllergens('Ốc bươu hấp sả', childAllergies), ['mollusc']);
      expect(AllergenMatcher.matchedAllergens('Cháo sò điệp', childAllergies), ['mollusc']);

      // Sữa hạt óc chó chỉ khớp tree_nut, KHÔNG khớp mollusc ('ốc').
      expect(AllergenMatcher.matchedAllergens('Sữa hạt óc chó', childAllergies), ['tree_nut']);

      // Các món rau củ/gia vị phổ biến KHÔNG được báo nhầm cá/mè/nhuyễn thể.
      expect(AllergenMatcher.matchedAllergens('Cam tươi tráng miệng', childAllergies), isEmpty);
      expect(AllergenMatcher.matchedAllergens('Canh cà chua trứng', childAllergies), isEmpty);
      expect(AllergenMatcher.matchedAllergens('Bò hầm cà rốt', childAllergies), isEmpty);
      expect(AllergenMatcher.matchedAllergens('Cà tím om đậu', childAllergies), isEmpty);
      expect(AllergenMatcher.matchedAllergens('Thịt luộc cà pháo', childAllergies), isEmpty);
      expect(AllergenMatcher.matchedAllergens('Canh chua me', childAllergies), isEmpty);
      expect(AllergenMatcher.matchedAllergens('Nước cốt me', childAllergies), isEmpty);
      expect(AllergenMatcher.matchedAllergens('Cánh gà sốt me', childAllergies), isEmpty);
      expect(AllergenMatcher.matchedAllergens('Mề gà xào mướp', childAllergies), isEmpty);
    });

    test('DATA-02: _studentAlert đọc cả allergen dạng String legacy và Map', () {
      final alerts = NutritionMapper.dietaryAlerts({
        'success': true,
        'classroomName': 'Lớp Mầm 1',
        'data': [
          {
            'studentId': 's1',
            'studentName': 'Bé A',
            'allergies': [
              'Đậu phộng',
              {'name': 'Hải sản', 'severity': 'severe', 'note': 'Sốc phản vệ'},
            ],
          },
        ],
      });
      expect(alerts.alerts.single.allergies, hasLength(2));
      expect(alerts.alerts.single.allergies.first.allergen, 'Đậu phộng');
      expect(alerts.alerts.single.allergies.first.severity, 'moderate');
      expect(alerts.alerts.single.allergies.last.allergen, 'Hải sản');
      expect(alerts.alerts.single.allergies.last.severity, 'severe');
    });

    test('DATA-02: dietaryAlerts ném MalformedResponseFailure khi thiếu hoặc sai kiểu data', () {
      expect(
        () => NutritionMapper.dietaryAlerts({'success': true, 'data': null}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => NutritionMapper.dietaryAlerts({'success': true, 'data': 'invalid'}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });

    test(
      'FR-002: dietaryAlerts và allergyWarnings fallback sang fullName hoặc studentId.fullName khi studentName rỗng',
      () {
        final alerts = NutritionMapper.dietaryAlerts({
          'success': true,
          'classroomName': 'Lớp Mầm 1',
          'data': [
            {
              'studentId': 's1',
              'studentName': '   ',
              'fullName': 'Nguyễn Ngọc Bảo Hân',
              'allergies': ['Tôm'],
            },
            {
              'studentId': {'_id': 's2', 'fullName': 'Trần Minh Khôi'},
              'allergies': ['Đậu phộng'],
            },
          ],
        });
        expect(alerts.alerts[0].studentName, 'Nguyễn Ngọc Bảo Hân');
        expect(alerts.alerts[1].studentId, 's2');
        expect(alerts.alerts[1].studentName, 'Trần Minh Khôi');
      },
    );

    test('T-10: mealServing và plannedClassServings giữ null khi thiếu số liệu (tuyệt đối không ép về 0)', () {
      final record = NutritionMapper.mealServing({
        '_id': 'ms-null',
        'dateKey': '2026-12-02',
        'classroomId': 'c1',
        'plannedAtCook': null,
        'cookedCount': null,
      });
      expect(record.plannedAtCook, isNull);
      expect(record.cookedCount, isNull);

      final planned = NutritionMapper.plannedClassServings({
        'success': true,
        'data': {
          'dateKey': '2026-12-02',
          'classBreakdown': [
            {'classroomId': 'c1', 'recommendedServings': null},
          ],
        },
      }, classroomId: 'c1');
      expect(planned, isNull);
    });
  });
}
