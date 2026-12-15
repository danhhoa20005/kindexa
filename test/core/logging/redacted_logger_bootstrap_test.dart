import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/logging/redacted_logger.dart';
import 'package:school_mobile/core/network/redacted_log_interceptor.dart';
import 'package:school_mobile/core/result/guard.dart';

typedef _LogRecord = ({String message, String name, String? error, StackTrace? stackTrace});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final capturedLogs = <_LogRecord>[];

  setUp(() {
    capturedLogs.clear();
    RedactedLogger.debugSink = ({required message, required name, error, stackTrace}) {
      capturedLogs.add((message: message, name: name, error: error, stackTrace: stackTrace));
    };
  });

  tearDown(() {
    RedactedLogger.debugSink = null;
  });

  group('HN-011 RedactedLogger + guardResult + RedactedLogInterceptor', () {
    test('RedactedLogger.log che PII/secrets trong cả message & error và truyền stackTrace', () {
      final trace = StackTrace.fromString('#0 testFrame (package:school_mobile/test.dart:1:1)');
      RedactedLogger.log(
        'Lỗi token Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ1MSJ9.sig1234567890 phone=0901234567',
        name: 'auth',
        error: Exception('email=ph@kindexa.vn cccd=079095001234 password="MySecret!"'),
        stackTrace: trace,
      );

      expect(capturedLogs, hasLength(1));
      final entry = capturedLogs.single;
      expect(entry.name, 'auth');
      expect(entry.message, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(entry.message, isNot(contains('0901234567')));
      expect(entry.message, contains('[REDACTED_JWT]'));
      expect(entry.message, contains('[REDACTED_PHONE]'));
      expect(entry.error, isNot(contains('ph@kindexa.vn')));
      expect(entry.error, isNot(contains('079095001234')));
      expect(entry.error, isNot(contains('MySecret!')));
      expect(entry.error, contains('[REDACTED_EMAIL]'));
      expect(entry.error, contains('[REDACTED_ID]'));
      expect(entry.stackTrace, same(trace));
    });

    test('guardResult chuyển TypeError qua RedactedLogger.log và trả MalformedResponseFailure', () async {
      final res = await guardResult<int>(() async {
        const Object raw = 'not-an-int';
        return raw as int;
      });

      expect(res.failureOrNull, isA<MalformedResponseFailure>());
      expect(capturedLogs, hasLength(1));
      expect(capturedLogs.single.name, 'data');
      expect(capturedLogs.single.message, 'Malformed response');
      expect(capturedLogs.single.stackTrace, isNotNull);
    });

    test('RedactedLogInterceptor che ObjectId lẫn PII/JWT qua RedactedLogger', () {
      const rawPath = '/students/65f1a2b3c4d5e6f708192a3b/contact/0912345678/ph@kindexa.vn';
      final cleaned = RedactedLogInterceptor.redactPath(rawPath);
      expect(cleaned, contains(':id'));
      expect(cleaned, isNot(contains('65f1a2b3c4d5e6f708192a3b')));
      expect(cleaned, isNot(contains('0912345678')));
      expect(cleaned, isNot(contains('ph@kindexa.vn')));

      final interceptor = RedactedLogInterceptor();
      final options = RequestOptions(path: rawPath, method: 'GET');
      interceptor.onRequest(options, RequestInterceptorHandler());
      interceptor.onResponse(Response<Object?>(requestOptions: options, statusCode: 200), ResponseInterceptorHandler());

      expect(capturedLogs, hasLength(1));
      expect(capturedLogs.single.name, 'http');
      expect(capturedLogs.single.message, contains('GET /students/:id/contact/[REDACTED_PHONE]/[REDACTED_EMAIL]'));
      expect(capturedLogs.single.message, isNot(contains('0912345678')));
    });
  });

  group('HN-004 & HN-011 bootstrap edge-to-edge & error handlers', () {
    test('bootstrap.dart bật SystemUiMode.edgeToEdge, thanh hệ thống trong suốt và không gọi developer.log thô', () {
      final src = File('lib/bootstrap.dart').readAsStringSync();
      expect(src, contains('SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)'));
      expect(src, contains('statusBarColor: Colors.transparent'));
      expect(src, contains('systemNavigationBarColor: Colors.transparent'));
      expect(src, contains('systemNavigationBarContrastEnforced: false'));
      expect(src, contains('RedactedLogger.installGlobalErrorHandlers()'));
      expect(src, contains('RedactedLogger.log('));
      expect(src, isNot(contains('developer.log(')));
    });

    test('installGlobalErrorHandlers định tuyến FlutterError và PlatformDispatcher.onError qua RedactedLogger', () {
      final prevFlutterError = FlutterError.onError;
      final prevPlatformError = PlatformDispatcher.instance.onError;
      addTearDown(() {
        FlutterError.onError = prevFlutterError;
        PlatformDispatcher.instance.onError = prevPlatformError;
      });

      RedactedLogger.installGlobalErrorHandlers();
      final stack = StackTrace.current;

      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('Crash phone=0987654321 email=gv@kindexa.vn'), stack: stack),
      );
      final handled = PlatformDispatcher.instance.onError!(
        ArgumentError('Bearer eyJhbGciOiJIUzI1NiJ9.eyJyb2xlIjoiZ3VhcmQifQ.xyz987654321'),
        stack,
      );

      expect(handled, isTrue);
      expect(capturedLogs, hasLength(2));
      expect(capturedLogs[0].message, isNot(contains('0987654321')));
      expect(capturedLogs[0].message, isNot(contains('gv@kindexa.vn')));
      expect(capturedLogs[0].stackTrace, same(stack));
      expect(capturedLogs[1].error, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(capturedLogs[1].error, contains('[REDACTED_JWT]'));
      expect(capturedLogs[1].stackTrace, same(stack));
    });
  });

  group('HN-011 check_architecture.dart RAW_DEV_LOG gate', () {
    test('chặn developer.log ngoài lib/core/logging/redacted_logger.dart và cho phép đúng file ngoại lệ', () {
      final tempDir = Directory.systemTemp.createTempSync('raw_dev_log_gate_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      File('${tempDir.path}/lib/core/logging/redacted_logger.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          "import 'dart:developer' as developer;\n"
          'void safeLog(String m) { developer.log(m); }\n',
        );
      File('${tempDir.path}/test/ok_test.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('void main() {}\n');

      final exe = Platform.resolvedExecutable;
      final lower = exe.toLowerCase();
      String dartBin = 'dart';
      if (lower.endsWith('/dart') || lower.endsWith(r'\dart.exe')) {
        dartBin = exe;
      } else {
        final binName = Platform.isWindows ? 'dart.exe' : 'dart';
        final sep = Platform.pathSeparator;
        var dir = File(exe).parent;
        for (var i = 0; i < 6; i++) {
          final candidate = File('${dir.path}${sep}dart-sdk${sep}bin$sep$binName');
          if (candidate.existsSync()) {
            dartBin = candidate.path;
            break;
          }
          final parent = dir.parent;
          if (parent.path == dir.path) break;
          dir = parent;
        }
      }
      final useShell = Platform.isWindows && dartBin == 'dart';

      final okRes = Process.runSync(dartBin, [
        'run',
        'tools/check_architecture.dart',
        '--root',
        tempDir.path,
      ], runInShell: useShell);
      expect(okRes.exitCode, 0, reason: '${okRes.stdout}\n${okRes.stderr}');

      File('${tempDir.path}/lib/features/leak/data/leak_source.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          "import 'dart:developer' as developer;\n"
          "void bad() { developer.log('raw pii'); }\n",
        );

      final failRes = Process.runSync(dartBin, [
        'run',
        'tools/check_architecture.dart',
        '--root',
        tempDir.path,
      ], runInShell: useShell);
      expect(failRes.exitCode, 1);
      expect(failRes.stderr.toString(), contains('RAW_DEV_LOG'));
    });
  });
}
