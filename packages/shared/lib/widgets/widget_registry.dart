/// Canonical metadata for dashboard widgets — one title, one icon per
/// widget id, shared by every node so the same tool looks the same on
/// every dashboard.
///
/// Resolution order everywhere: a site-def's explicit
/// `content.title`/`content.icon` wins (deliberate per-site naming like
/// "Policies" is fine), then this registry, then a derived fallback.
/// Keep [WidgetMeta.emoji] in sync with [WidgetMeta.icon] — the emoji
/// is for text-only surfaces (OPA nav, overview tiles) while `icon` is
/// the phosphor class used by dashboard chrome.
library tendrilmesh_shared.widgets.widget_registry;

class WidgetMeta {
  const WidgetMeta({required this.title, required this.icon, this.emoji = '🧩'});

  /// Canonical display title.
  final String title;

  /// Phosphor icon class (e.g. `ph ph-users`) for dashboard chrome.
  final String icon;

  /// Emoji fallback for surfaces that render plain text (OPA nav).
  final String emoji;
}

/// Mutable so optional packages (e.g. tendrilmesh_village) can register
/// their widget metadata at install time.
final Map<String, WidgetMeta> widgetRegistry = {
  // ── Administration ──────────────────────────────────────────────
  'user_management': WidgetMeta(
      title: 'User Management', icon: 'ph ph-users', emoji: '👥'),
  'site_configurator': WidgetMeta(
      title: 'Site Configurator', icon: 'ph ph-sliders', emoji: '🎛️'),
  'remote_admin': WidgetMeta(
      title: 'Node Admin', icon: 'ph ph-desktop-tower', emoji: '🖥️'),
  'node_console': WidgetMeta(
      title: 'Node Console', icon: 'ph ph-terminal-window', emoji: '💻'),
  'node_monitor': WidgetMeta(
      title: 'Node Monitor', icon: 'ph ph-cpu', emoji: '📊'),
  'diagnostics': WidgetMeta(
      title: 'Diagnostics', icon: 'ph ph-stethoscope', emoji: '🩺'),
  'server_log_viewer': WidgetMeta(
      title: 'Server Logs', icon: 'ph ph-file-text', emoji: '📄'),
  'ui_log_viewer': WidgetMeta(
      title: 'UI Log', icon: 'ph ph-terminal', emoji: '🖥️'),
  'network_users': WidgetMeta(
      title: 'Network Users', icon: 'ph ph-users-three', emoji: '🧑‍🤝‍🧑'),
  'reputation_trust': WidgetMeta(
      title: 'Reputation & Trust', icon: 'ph ph-shield-check', emoji: '🛡️'),
  'websites': WidgetMeta(
      title: 'Websites', icon: 'ph ph-globe-hemisphere-west', emoji: '🌐'),
  'website_requests': WidgetMeta(
      title: 'Website Requests', icon: 'ph ph-tray', emoji: '📥'),
  'website_traffic_analytics': WidgetMeta(
      title: 'Traffic', icon: 'ph ph-chart-line', emoji: '📈'),
  'social_reports': WidgetMeta(
      title: 'Social Reports', icon: 'ph ph-flag', emoji: '🚩'),
  'page_sections': WidgetMeta(
      title: 'Page Content', icon: 'ph ph-note-pencil', emoji: '📝'),

  // ── People / profile ────────────────────────────────────────────
  'profile': WidgetMeta(title: 'Profile', icon: 'ph ph-user', emoji: '👤'),
  'client_manager': WidgetMeta(
      title: 'Clients', icon: 'ph ph-users-three', emoji: '👥'),
  'fanbase': WidgetMeta(
      title: 'Fanbase', icon: 'ph ph-heart', emoji: '💜'),
  'comments_admin': WidgetMeta(
      title: 'Comments', icon: 'ph ph-chats', emoji: '💬'),
  'support_admin': WidgetMeta(
      title: 'Support', icon: 'ph ph-ticket', emoji: '🎫'),
  'messages': WidgetMeta(
      title: 'Messages', icon: 'ph ph-envelope-simple', emoji: '✉️'),

  // ── Content / publishing ────────────────────────────────────────
  'pencraft_board': WidgetMeta(
      title: 'Editorial Board', icon: 'ph ph-pen-nib', emoji: '✏️'),
  'blogs': WidgetMeta(title: 'Blog', icon: 'ph ph-pencil-line', emoji: '📝'),
  'series_admin': WidgetMeta(
      title: 'Series', icon: 'ph ph-rows', emoji: '🗂️'),
  'events': WidgetMeta(
      title: 'Events', icon: 'ph ph-calendar-blank', emoji: '📅'),
  'media': WidgetMeta(title: 'Media', icon: 'ph ph-image', emoji: '🖼️'),
  'statuses': WidgetMeta(
      title: 'Statuses', icon: 'ph ph-circle-dashed', emoji: '💬'),
  'documents': WidgetMeta(
      title: 'Documents', icon: 'ph ph-folder', emoji: '📁'),
  'asset_library': WidgetMeta(
      title: 'Asset Library', icon: 'ph ph-images', emoji: '🗂️'),
  'release_dates': WidgetMeta(
      title: 'Release Dates', icon: 'ph ph-calendar-blank', emoji: '📅'),

  // ── Commerce / money ────────────────────────────────────────────
  'commerce_admin': WidgetMeta(
      title: 'Commerce', icon: 'ph ph-storefront', emoji: '🛍️'),
  'order_list': WidgetMeta(
      title: 'Orders', icon: 'ph ph-package', emoji: '📦'),
  'store_cart': WidgetMeta(
      title: 'Cart', icon: 'ph ph-shopping-cart', emoji: '🛒'),
  'catalog_list': WidgetMeta(
      title: 'Catalog', icon: 'ph ph-list', emoji: '📋'),
  'merch': WidgetMeta(title: 'Merch', icon: 'ph ph-t-shirt', emoji: '👕'),
  'donations': WidgetMeta(
      title: 'Donations', icon: 'ph ph-hand-heart', emoji: '❤️'),
  'ledger_view': WidgetMeta(
      title: 'Ledger', icon: 'ph ph-money', emoji: '💰'),
  'driver_ledger': WidgetMeta(
      title: 'Driver Ledger', icon: 'ph ph-truck', emoji: '🚚'),

  // ── Scheduling / operations ─────────────────────────────────────
  'schedule_calendar': WidgetMeta(
      title: 'Calendar', icon: 'ph ph-calendar-blank', emoji: '📆'),
  'availability_editor': WidgetMeta(
      title: 'Availability', icon: 'ph ph-clock', emoji: '🕐'),
  'booking_manager': WidgetMeta(
      title: 'Bookings', icon: 'ph ph-calendar-check', emoji: '📅'),
  'asset_schedule': WidgetMeta(
      title: 'Asset Schedule', icon: 'ph ph-calendar', emoji: '🗓️'),
  'workflow_board': WidgetMeta(
      title: 'Workflow', icon: 'ph ph-kanban', emoji: '📋'),
  'projects': WidgetMeta(
      title: 'Projects', icon: 'ph ph-briefcase', emoji: '🚀'),
  'timeline_manager': WidgetMeta(
      title: 'Timeline', icon: 'ph ph-clock-counter-clockwise', emoji: '🕰️'),
  'gate_log': WidgetMeta(
      title: 'Gate Log', icon: 'ph ph-clipboard-text', emoji: '📋'),
  'recall_list': WidgetMeta(
      title: 'Recalls', icon: 'ph ph-warning', emoji: '⚠️'),
  'housekeeping': WidgetMeta(
      title: 'Housekeeping', icon: 'ph ph-broom', emoji: '🧹'),
  'venues': WidgetMeta(
      title: 'Venues', icon: 'ph ph-map-pin', emoji: '📍'),
  'treatment_notes': WidgetMeta(
      title: 'Treatment Notes', icon: 'ph ph-notebook', emoji: '📓'),
  'odontogram': WidgetMeta(
      title: 'Odontogram', icon: 'ph ph-tooth', emoji: '🦷'),
  'grant_board': WidgetMeta(
      title: 'Grants', icon: 'ph ph-handshake', emoji: '🤝'),
  'floorplan': WidgetMeta(
      title: 'Floorplan', icon: 'ph ph-ruler', emoji: '📐'),
  'folio_view': WidgetMeta(
      title: 'Folio', icon: 'ph ph-book-open', emoji: '📖'),
  'music_manager': WidgetMeta(
      title: 'Music', icon: 'ph ph-music-notes', emoji: '🎵'),

  // ── Village / network / commons ─────────────────────────────────
  'digital_commons': WidgetMeta(
      title: 'Digital Commons', icon: 'ph ph-share-network', emoji: '📚'),
  'bulletin_board': WidgetMeta(
      title: 'Bulletin Board', icon: 'ph ph-newspaper', emoji: '📌'),
  'organizations': WidgetMeta(
      title: 'Organizations', icon: 'ph ph-buildings', emoji: '🏛️'),
};

/// Canonical meta for a widget/app/template id, or null when the id
/// isn't a known widget (site-defs may still declare custom ones).
WidgetMeta? widgetMeta(String? id) {
  if (id == null || id.isEmpty) return null;
  return widgetRegistry[id];
}
