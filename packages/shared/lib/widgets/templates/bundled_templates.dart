/// WASM-bundled fallback templates (G.1).
///
/// Resolution order for a widget template is: node site-definition
/// override → node `storage/templates/` file → trusted mesh peers →
/// these bundled copies → "template unavailable". Bundled templates
/// keep first-load and offline rendering working; they should mirror
/// the canonical copies shipped in `trellis-node/storage/templates/`.
library;

const Map<String, String> bundledTemplates = {
  'village_social': '''
<div class="tpl-village-social">
  {{#if me.user}}
    <div class="tpl-vs-identity">
      <span class="tpl-vs-name">{{me.user.name}}</span>
      <span class="tpl-vs-meta">{{me.friend_count}} friends · {{me.villages.length}} villages</span>
    </div>
  {{/if}}
  <div class="tpl-vs-stats">
    <span>{{feed.counts.friends}} friends</span>
    <span>{{feed.counts.reachable}} reachable</span>
    {{#if notifications.unread}}
      <a class="tpl-vs-unread" href="/social/chat">{{notifications.unread}} unread</a>
    {{/if}}
  </div>
  {{#if feed.posts}}
    <ul class="tpl-vs-feed">
      {{#each feed.posts}}
        <li class="tpl-vs-post">
          <span class="tpl-vs-author">{{author.name}}</span>
          <span class="tpl-vs-body">{{body}}</span>
        </li>
      {{/each}}
    </ul>
    <a class="tpl-vs-more" href="/social">Open /social →</a>
  {{else}}
    <p class="tpl-vs-empty">No posts yet — <a href="/social">say hello</a>.</p>
  {{/if}}
</div>''',
};
