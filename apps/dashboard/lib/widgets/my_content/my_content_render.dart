import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';
import 'my_content_service.dart';
import '../notification_service.dart';
import 'dart:async';

HTMLDivElement initializeMyContentRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '600px';
  final String h = config['height'] != null ? '${config['height']}px' : '400px';
  final MyContentService service = MyContentService();
  service.initialize();
  locator.register<MyContentService>(service);

  // Notifications
  final notify = locator.get<NotificationService>();

  // Resolve StyleResolver
  final styleResolver = locator.get<StyleResolver>();

  // Resolve styles from config
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  // Main UI Card Element Frame Container
  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card my-content $styleClassName';
  card.style.width = w;
  card.style.height = h;

  // --- POLLING TRACKERS (Scoped inside function closure) ---
  final Map<int, HTMLDivElement> renderedCards = {};
  final Set<int> knownAssetIds = {};

  // Outer references for layout framework (Instantiated immediately so they always exist)
  final tabHeaderBar = document.createElement('div') as HTMLDivElement
    ..className = 'tab-header-bar';
  final tabContentWrapper = document.createElement('div') as HTMLDivElement
    ..className = 'tab-content-wrapper';

  final Map<String, HTMLDivElement> panels = {};
  final Map<String, HTMLButtonElement> tabButtons = {};

  // Append layout skeletons to the card upfront
  card.appendChild(tabHeaderBar);
  card.appendChild(tabContentWrapper);

  // Core update function to fetch and diff data
  void checkForUpdates() {
    service.loadAssets().then((assets) {
      // 1. Diffing and Dynamic Tab Allocation Phase
      final incomingIds = <int>{};

      for (final asset in assets) {
        final id = asset['id'] as int;
        final type = asset['type'] ?? 'unknown';
        incomingIds.add(id);

        // SYSTEM PATCH: If a brand-new asset type drops in, dynamically spawn its tab structures
        if (!panels.containsKey(type)) {
          final button = document.createElement('button') as HTMLButtonElement;
          button.innerText = type.toUpperCase();
          button.className = 'tab-button';

          final panel = document.createElement('div') as HTMLDivElement;
          panel.className = 'tab-panel asset-grid';
          panel.style.display = 'none';

          panels[type] = panel;
          tabButtons[type] = button;

          button.onClick.listen((_) {
            panels.forEach((_, p) => p.style.display = 'none');
            tabButtons.forEach((_, b) => b.classList.remove('active'));
            panel.style.display = 'grid';
            button.classList.add('active');
          });

          tabHeaderBar.appendChild(button);
          tabContentWrapper.appendChild(panel);

          // If this is the absolute first tab added to the interface, auto-click it
          if (panels.length == 1) {
            button.click();
          }
        }

        // SCENARIO A: Brand new asset found -> Build card, map it, append it
        if (!knownAssetIds.contains(id)) {
          final targetPanel = panels[type];

          if (targetPanel != null) {
            final itemCard = document.createElement('div') as HTMLDivElement;
            itemCard.className = 'asset-thumb-card';

            final img = document.createElement('img') as HTMLImageElement;
            img.src = asset['url'] ?? '';
            img.alt = asset['name'] ?? '';
            img.className = 'asset-thumb';

            final title = document.createElement('span') as HTMLSpanElement;
            title.innerText = asset['name'] ?? '';

            final deleteBtn =
                document.createElement('button') as HTMLButtonElement;
            deleteBtn.innerText = 'X';
            deleteBtn.className = 'delete-btn';
            deleteBtn.onClick.listen((_) {
              TrellisLogger.debug('Deleting asset ID: $id');
              service.deleteAsset(id).then((_) {
                itemCard.remove();
                renderedCards.remove(id);
                knownAssetIds.remove(id);
                notify.announce('Asset removed successfully');

                // Optional: If panel becomes empty and you want to clean up the tab, you could handle it here.
              }, onError: (e) {
                notify.announce('Failed to remove asset');
              });
            });

            itemCard.appendChild(img);
            itemCard.appendChild(title);
            itemCard.appendChild(deleteBtn);

            // Store local state mappings
            renderedCards[id] = itemCard;
            knownAssetIds.add(id);

            // Inject smoothly into DOM grid without refreshing layout
            targetPanel.appendChild(itemCard);
          }
        }
      }

      // SCENARIO B: Clean up assets deleted on remote backend
      final removedIds = knownAssetIds.difference(incomingIds);
      for (final id in removedIds) {
        renderedCards[id]?.remove();
        renderedCards.remove(id);
        knownAssetIds.remove(id);
      }
    });
  }

  // Trigger the first load immediately
  checkForUpdates();

  // Run updates periodically every 5 seconds
  final timer =
      Timer.periodic(const Duration(seconds: 5), (_) => checkForUpdates());

  return card;
}
