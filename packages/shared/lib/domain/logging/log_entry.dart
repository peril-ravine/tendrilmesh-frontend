library tendrilmesh_shared.domain.logging.log_entry;

/// One structured log record — the currency passed between the
/// platform-neutral log bus and whatever transport displays it.
class LogEntry {
  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.source,
    this.error,
    this.stackTrace,
  });

  final String timestamp;
  final String level;
  final String message;

  /// Subsystem that emitted the entry ('api', 'ws', 'video', 'reverb',
  /// 'ui', …) — lets viewers filter by origin.
  final String? source;
  final String? error;
  final String? stackTrace;

  Map<String, dynamic> toMap() => {
        'timestamp': timestamp,
        'level': level,
        'message': message,
        if (source != null) 'source': source,
        if (error != null) 'error': error,
        if (stackTrace != null) 'stack_trace': stackTrace,
      };
}

