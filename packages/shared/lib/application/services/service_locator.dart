library trellis_shared.application.service_locator;

import 'package:trellis_shared/trellis_shared.dart';

/// A lightweight, type-safe service locator container
class ServiceLocator {
  ServiceLocator._internal();
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;

  final Map<Type, dynamic> _registry = {};

  /// Register a concrete service instance under its Type interface
  void register<T>(T service) {
    _registry[T] = service;
  }

  /// Retrieve a registered service instance securely
  T get<T>() {
    final service = _registry[T];
    if (service == null) {
      throw StateError('Service Locator: No instance registered for type $T. Make sure it is initialized in main.dart.');
    }
    return service as T;
  }
}

/// Global shortcut instance for easy access across the framework
final locator = ServiceLocator();