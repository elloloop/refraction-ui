/// Refraction UI telemetry — a Dart port of `@refraction-ui/logger`: the same
/// records, policy, scrubbing, sampling and batching, and the same requests to
/// the collector `endpoint` the app supplies.
///
/// ```dart
/// import 'package:refraction_ui/refraction_ui.dart';
///
/// final telemetry = createTelemetry(const TelemetryConfig(
///   app: 'interview-service',
///   env: TelemetryEnv.production,
///   endpoint: 'https://collector.example/ingest', // optional
///   release: '1.4.0',                              // needed to send
///   environment: 'prod',                           // needed to send
///   sampleRate: 0.25,                              // optional
///   redactKeys: ['password', 'token'],             // optional
/// ));
///
/// telemetry.warn('rate limited', {'route': '/v1/answer'});
///
/// final session = telemetry.child({'sessionId': 's-123'});
/// final turn = session.child({'turnId': 't-7'});
///
/// final span = turn.startSpan('llm-call', {'model': 'gpt'});
/// try {
///   // ... async work ...
///   span.end();
/// } catch (err) {
///   span.end(SpanEndOptions(error: err));
/// }
///
/// await telemetry.flush();
/// ```
library;

// Types (vendor-neutral — no Faro/Grafana/OTel type is exported).
export 'types.dart'
    show
        LogLevel,
        LogLevelName,
        LEVEL_ORDER,
        LogContext,
        LogRecord,
        SpanRecord,
        SpanError,
        TelemetrySink,
        TelemetryEnv,
        TelemetryEnvName,
        TelemetryConfig,
        TelemetrySdk,
        TelemetrySpans,
        CollectorSeams,
        Deliver,
        Delivery,
        SetTimer,
        ExceptionRecord,
        ExceptionSink,
        EventRecord,
        EventSink,
        CallReport,
        CallRecord,
        WorkLogged,
        WorkReport,
        WorkRecord,
        TraceSink,
        MeasurementRecord,
        MeasurementSink,
        ClosingSink,
        StoppableSink,
        Work,
        WorkLog,
        SpanEndOptions,
        Logger,
        Span,
        Telemetry;

// What reports may carry.
export 'policy.dart'
    show
        TelemetryPolicy,
        ErrorDescription,
        ReportedError,
        maxValueLength,
        refusedName,
        refusedKeysField;

export 'stack_frames.dart' show StackFrame, stackFrames;

export 'scrub.dart' show scrubText, scrubUrl, scrubPath, isSecretParameter;

// The collector an `endpoint` is sent to.
export 'collector_sink.dart' show CollectorSink, collectorSinkName;

// Manager.
export 'telemetry_manager.dart' show createTelemetry;

// Presets.
export 'presets.dart' show TelemetryPreset, PRESETS, resolvePreset;

// Built-in transports.
export 'console_sink.dart'
    show
        createConsoleSink,
        ConsoleSinkOptions,
        ConsoleLike,
        logRecordToJson,
        spanRecordToJson;

// Vendor engine (internal abstraction behind TelemetrySink; Wave 1 binding).
export 'faro_engine.dart'
    show
        createFaroSink,
        FaroEngineOptions,
        FaroTransport,
        flattenContext,
        faroLevelName;

// Kill switch.
export 'noop.dart' show createNoopTelemetry;

// Utilities.
export 'redact.dart' show redact;

// Mock sink (for testing).
export 'mock_sink.dart' show createMockSink, MockSinkExtended;

// App-exit / app-background flush hook (web pagehide and hidden; elsewhere the
// app leaving the screen).
export 'lifecycle.dart' show LifecycleHook, LifecycleSubscription;

// ---- Wave-1 mobile/desktop layer (all internal behind the surface) -------
// The public API/structure is unchanged and identical across every target;
// these are additive helpers — platform differences stay behind conditional
// imports.

// Durable offline queue + retry/backoff sink (wraps any transport sink).
export 'durable_sink.dart'
    show
        createDurableSink,
        DurableSink,
        DurableSinkOptions,
        DurableSinkTransport,
        RecordingDurableTransport,
        durableSinkPending;

// Pluggable durable store (platform-selected; injectable for tests).
export 'durable_store.dart'
    show DurableStore, MemoryDurableStore, resolveDurableStore;

// Native device/app context auto-attach.
export 'native_context.dart' show NativeContext, NativeContextOverrides;

// Crash capture + crash-on-next-launch.
export 'crash_capture.dart'
    show installCrashCapture, TelemetryCrashGuard, debugWritePersistedCrash;

// Isolate-aware ingestion (background-isolate logs aren't lost).
export 'isolate_queue.dart' show TelemetryIsolateHost, createIsolateLogger;

// ATT/IDFA gating + consent sequencing (no IDs before consent).
export 'att_gate.dart' show TelemetryConsent, TrackingState;

// One-call mobile/desktop integration (additive; same usage as
// createTelemetry — context auto-attach + crash + consent).
export 'mobile.dart' show installMobileTelemetry, MobileTelemetry;
export 'telemetry_provider.dart' show TelemetryProvider;
