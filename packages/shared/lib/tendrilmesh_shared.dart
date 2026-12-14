library tendrilmesh_shared;

// Domain entities
export 'domain/template_renderer.dart';
export 'domain/entities/site_config.dart';
export 'domain/entities/page.dart';
export 'domain/entities/page_meta.dart';
export 'domain/entities/section.dart';

// Domain value objects
export 'domain/value_objects/color_scheme.dart';

// Domain models
export 'domain/models/user_role.dart';
export 'domain/models/permission.dart';

// Application services
export 'application/services/config_service.dart';
export 'application/services/auth_service.dart';
export 'application/services/permission_service.dart';
export 'application/services/realtime_service.dart';
export 'application/services/layout_mode_service.dart';
export 'application/services/dashboard_layout_service.dart';
export 'application/services/dashboard_theme_service.dart';
export 'application/services/widget_visibility_service.dart';
export 'application/services/analytics_service.dart';
export 'application/services/app_logger.dart';
export 'application/services/service_locator.dart';
export 'application/services/style_resolver.dart';
export 'application/services/widget_poller.dart';
export 'application/services/bind_service.dart';
export 'application/services/dependency_service.dart';
export 'application/services/offline_outbox.dart';

// Infrastructure
export 'infrastructure/api_client.dart';
export 'infrastructure/websocket_client.dart';
export 'domain/logging/log_bus.dart';
export 'domain/logging/log_entry.dart';
export 'infrastructure/logger.dart';
export 'infrastructure/web_log_transport.dart';

// Video (WebRTC mesh + transport seam)
export 'video/video_room.dart';
export 'video/mesh_video_room.dart';

// Presentation
export 'presentation/flatplan.dart';
export 'presentation/flatplan_editor.dart';
export 'presentation/flatplan_export.dart';
export 'presentation/section_registry.dart';
export 'presentation/sections/hero_section.dart';
export 'presentation/sections/body_section.dart';
export 'presentation/sections/header_section.dart';
export 'presentation/sections/footer_section.dart';
export 'presentation/site_brand.dart';

// Dashboard widgets (shared so any host app can mount them into div2d/div3d)
export 'widgets/widgets.dart';
export 'widgets/load_widgets.dart';
export 'widgets/notification_service.dart';
