import 'package:flutter_test/flutter_test.dart';
import 'package:skillpathai/core/ai/ai_config.dart';
import 'package:skillpathai/core/ai/ai_service.dart';
import 'package:skillpathai/models/student_profile_model.dart';
import 'package:skillpathai/models/task_model.dart';
import 'package:skillpathai/workflows/roadmap/roadmap_validator.dart';
import 'package:skillpathai/workflows/study_plans/study_plan_validator.dart';
import 'package:skillpathai/workflows/tasks/task_validator.dart';

void main() {
  group('AIConfig serialization', () {
    test('normalizes trailing slash and builds endpoints', () {
      const config = AIConfig(
        baseUrl: 'http://192.168.56.1:1234/v1///',
        model: 'qwen/qwen3-vl-4b',
      );
      expect(config.normalizedBaseUrl, 'http://192.168.56.1:1234/v1');
      expect(
        config.chatEndpoint,
        'http://192.168.56.1:1234/v1/chat/completions',
      );
      expect(config.modelsEndpoint, 'http://192.168.56.1:1234/v1/models');
      expect(config.hasValidUrl, isTrue);

      final roundTrip = AIConfig.fromJson(config.toJson());
      expect(roundTrip.baseUrl, config.normalizedBaseUrl);
      expect(roundTrip.model, config.model);
      expect(config.isLikelyVirtualBoxAdapter, isTrue);
    });

    test('auto-appends /v1 and strips pasted endpoint suffixes', () {
      expect(
        const AIConfig(baseUrl: 'http://192.168.1.15:1234').normalizedBaseUrl,
        'http://192.168.1.15:1234/v1',
      );
      expect(
        const AIConfig(baseUrl: 'http://192.168.1.15:1234/v1/chat/completions')
            .normalizedBaseUrl,
        'http://192.168.1.15:1234/v1',
      );
      expect(
        const AIConfig(baseUrl: 'http://192.168.1.15:1234/api/v1/chat')
            .normalizedBaseUrl,
        'http://192.168.1.15:1234/v1',
      );
      expect(
        const AIConfig(baseUrl: 'http://192.168.1.15:1234/v1')
            .isLikelyVirtualBoxAdapter,
        isFalse,
      );
    });
  });

  group('StudentProfileModel serialization', () {
    test('round-trips complete profile fields', () {
      final profile = StudentProfileModel(
        name: 'Aarav Sharma',
        age: 20,
        location: 'Bengaluru',
        college: 'ABC Engineering College',
        degree: 'B.Tech',
        branch: 'CSE',
        semester: '5th Semester',
        graduationYear: 2027,
        careerGoal: 'Android Developer',
        preferredJobRole: 'Flutter Engineer',
        preferredDomain: 'Mobile Development',
        targetCompanies: const ['Google', 'Flipkart'],
        programmingLanguages: const ['Kotlin', 'Dart'],
        frameworks: const ['Flutter'],
        tools: const ['Git', 'Android Studio'],
        skillLevels: const {'Kotlin': 'Intermediate', 'Dart': 'Beginner'},
        dailyAvailableHours: 3.0,
        learningPreference: 'Practical Projects',
        shortTermGoals: const ['Build 2 apps'],
        longTermGoals: const ['Get an internship'],
        preferredLanguage: 'English',
        aiResponseStyle: 'Step-by-Step Explanations',
      );

      final restored = StudentProfileModel.fromJson(profile.toJson());
      expect(restored.name, 'Aarav Sharma');
      expect(restored.preferredDomain, 'Mobile Development');
      expect(restored.skillLevels['Kotlin'], 'Intermediate');
      expect(restored.dailyAvailableHours, 3.0);
    });
  });

  group('JSON extraction', () {
    test('extracts JSON wrapped in markdown fences and prose', () {
      const raw = '''
Here is your result:
```json
{"title": "Test", "value": 42}
```
Hope this helps!
''';
      final parsed = AIService.extractJsonObject(raw);
      expect(parsed, isNotNull);
      expect(parsed!['title'], 'Test');
      expect(parsed['value'], 42);
    });
  });

  group('RoadmapValidator', () {
    test('validates schema and replaces untrusted IDs', () {
      final roadmap = RoadmapValidator.validateAndBuild({
        'id': 'ai_untrusted',
        'title': 'Android Roadmap',
        'description': 'Learn Kotlin and Compose',
        'phases': [
          {
            'id': 'fake_phase',
            'title': 'Foundations',
            'subtitle': 'Core Kotlin',
            'duration': '3 weeks',
            'tasks': [
              {
                'id': 'fake_task',
                'title': 'Variables & Functions',
                'description': 'Practice basics',
                'estimatedHours': 6,
                'priority': 'high',
              },
              {'title': '   '},
            ],
          },
        ],
      });

      expect(roadmap.phases.length, 1);
      expect(roadmap.phases.first.id, isNot('fake_phase'));
      expect(roadmap.phases.first.tasks.length, 1);
      expect(roadmap.phases.first.tasks.first.id, isNot('fake_task'));
      expect(roadmap.phases.first.tasks.first.priority, 'high');
    });

    test('rejects empty phases', () {
      expect(
        () =>
            RoadmapValidator.validateAndBuild({'title': 'Empty', 'phases': []}),
        throwsA(isA<RoadmapValidationException>()),
      );
    });
  });

  group('TaskValidator & StudyPlanValidator', () {
    test('deduplicates task titles and builds due dates', () {
      final draft = TaskValidator.validateAndBuild({
        'title': 'Tomorrow Plan',
        'tasks': [
          {
            'title': 'Study DSA',
            'estimatedHours': 2,
            'priority': 'high',
            'dayOffset': 1,
          },
          {
            'title': 'study dsa',
            'estimatedHours': 1,
            'priority': 'low',
            'dayOffset': 1,
          },
        ],
      });
      expect(draft.tasks.length, 1);
      expect(draft.tasks.first.priority, TaskPriority.high);
    });

    test('validates study sessions', () {
      final plan = StudyPlanValidator.validateAndBuild(
        {
          'title': 'Week 1',
          'sessions': [
            {
              'title': 'Flutter State',
              'topic': 'Provider basics',
              'dayOffset': 0,
              'startTime': '18:00',
              'durationHours': 1.5,
              'priority': 'high',
            },
          ],
        },
        startDate: DateTime(2026, 12, 29),
        dailyHours: 2.0,
      );
      expect(plan.sessions.length, 1);
      expect(plan.totalPlannedHours, 1.5);
    });
  });
}
