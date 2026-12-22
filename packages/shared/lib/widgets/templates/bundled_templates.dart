/// WASM-bundled fallback templates (G.1).
///
/// Resolution order for a widget template is: node site-definition
/// override → node `storage/templates/` file → trusted mesh peers →
/// these bundled copies → "template unavailable". Bundled templates
/// keep first-load and offline rendering working; they should mirror
/// the canonical copies shipped in `tendrilmesh-node/storage/templates/`.
library;

const Map<String, String> bundledTemplates = {  'node_monitor': '''
<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">
  <button type="button" class="tab-button active" data-tab="nodes">Nodes</button>
  <button type="button" class="tab-button" data-tab="summary">Summary</button>
  <button type="button" class="tab-button" data-tab="topology">Topology</button>
  <button type="button" class="tab-button" data-tab="histogram">Member reputation</button>
</div>

<div data-tab-pane="nodes">
  {{#if nodes.self}}
  <div class="content-item-meta" style="margin-bottom:8px;">
    This host: {{nodes.self.host}} · uptime {{nodes.self.uptime_label}}
  </div>
  {{/if}}
  <div style="margin-bottom:8px;">
    <select data-set="seen" data-refresh style="padding:4px 8px;font-size:0.78rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
      <option value="all">All nodes</option>
      <option value="online">Online only</option>
      <option value="offline">Offline only</option>
    </select>
  </div>
  {{#each nodes.nodes}}
  <div class="content-item" style="margin-bottom:6px;">
    <div class="content-item-title">{{display_name}}</div>
    <div class="content-item-meta">
      {{address}}:{{port}} · {{access_level}} · ★{{reputation_score}}
      {{#if trust_label}}· trust {{trust_label}}{{/if}}
      · {{geographic_region}}
      · <span class="nm-status nm-status-{{status}}">{{status}}</span>
      · seen {{last_seen_label}}
    </div>
  </div>
  {{else}}
  <div class="content-item-meta">No nodes to show for this filter.</div>
  {{/each}}
</div>

<div data-tab-pane="summary" style="display:none;">
  <div style="display:flex;gap:12px;margin-bottom:16px;">
    <div class="content-item" style="flex:1;text-align:center;">
      <div style="font-size:1.6rem;font-weight:bold;">{{summary.nodes.total}}</div>
      <div class="content-item-meta">Total nodes</div>
    </div>
    <div class="content-item" style="flex:1;text-align:center;">
      <div style="font-size:1.6rem;font-weight:bold;">{{summary.nodes.active}}</div>
      <div class="content-item-meta">Active</div>
    </div>
    <div class="content-item" style="flex:1;text-align:center;">
      <div style="font-size:1.6rem;font-weight:bold;">{{summary.nodes.recently_seen_24h}}</div>
      <div class="content-item-meta">Seen 24h</div>
    </div>
  </div>
  <div style="display:flex;gap:12px;margin-bottom:16px;">
    <div class="content-item" style="flex:1;text-align:center;">
      <div style="font-size:1.6rem;font-weight:bold;">{{summary.trust_relationships.active}}</div>
      <div class="content-item-meta">Active trust</div>
    </div>
    <div class="content-item" style="flex:1;text-align:center;">
      <div style="font-size:1.6rem;font-weight:bold;">{{summary.trust_relationships.total}}</div>
      <div class="content-item-meta">Total trust</div>
    </div>
  </div>
  <h4>Member reputation tiers</h4>
  <table class="data-table">
    {{#each summary.reputation_distribution_rows}}
    <tr><td>{{tier}}</td><td>{{count}}</td></tr>
    {{/each}}
  </table>
</div>

<div data-tab-pane="topology" style="display:none;">
  <h4>Active nodes ({{topology.nodes.length}})</h4>
  {{#each topology.nodes}}
  <div class="content-item" style="margin-bottom:6px;">
    <div class="content-item-title">{{label}}</div>
    <div class="content-item-meta">{{tier}} · ★{{reputation}} · {{region}}</div>
  </div>
  {{else}}
  <div class="content-item-meta">No active nodes.</div>
  {{/each}}
  <h4 style="margin-top:16px;">Trust edges ({{topology.edges.length}})</h4>
  {{#each topology.edges}}
  <div class="content-item" style="margin-bottom:6px;">
    <div class="content-item-meta">{{from_label}} → {{to_label}} · trust {{weight}}</div>
  </div>
  {{else}}
  <div class="content-item-meta">No active trust relationships.</div>
  {{/each}}
</div>

<div data-tab-pane="histogram" style="display:none;">
  <p class="content-item-meta" style="margin-bottom:8px;">Network member reputation scores (users, not nodes).</p>
  {{#each histogram.histogram_rows}}
  <div style="display:flex;align-items:center;gap:8px;margin-bottom:6px;">
    <span style="width:64px;font-size:0.8rem;">{{bucket}}</span>
    <div style="flex:1;background:var(--surface-2,#eee);border-radius:3px;">
      <div style="width:{{pct}}%;height:16px;background:var(--primary);border-radius:3px;"></div>
    </div>
    <span style="width:40px;text-align:right;font-size:0.8rem;">{{count}}</span>
  </div>
  {{else}}
  <div class="content-item-meta">No reputation data.</div>
  {{/each}}
</div>
''',
  'venues': '''
<input type="search" data-set="q" data-refresh
  placeholder="Search venues…"
  style="width:100%;margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">

<details data-form style="margin-bottom:10px;">
  <summary style="cursor:pointer;font-size:0.85rem;">+ New venue</summary>
  <div style="display:flex;flex-direction:column;gap:6px;margin-top:8px;">
    <input name="name" type="text" placeholder="Name *" class="venues-input">
    <input name="location" type="text" placeholder="Location (city, region)">
    <input name="address" type="text" placeholder="Address">
    <input name="notes" type="text" placeholder="Notes">
    <input type="hidden" name="status" value="active">
    <div>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
        data-post="/admin/venues" data-collect>Create venue</button>
    </div>
  </div>
</details>

{{#each venues.data}}
<div class="venues-row" style="margin-bottom:8px;">
  <div style="display:flex;align-items:center;gap:8px;">
    <strong>{{name}}</strong>
    <span class="venues-status-tag" style="font-size:0.7rem;opacity:0.7;">{{status}}</span>
  </div>
  <div class="venues-row-meta" style="font-size:0.78rem;opacity:0.75;">
    {{location}}{{#if location}}{{#if address}} · {{/if}}{{/if}}{{address}}
  </div>
  <div style="display:flex;gap:6px;margin-top:4px;">
    {{#ifeq status active}}
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
      data-method="PUT" data-post="/admin/venues/{{id}}"
      data-body='{"status":"archived"}'>Archive</button>
    {{/ifeq}}
    {{#ifeq status archived}}
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
      data-method="PUT" data-post="/admin/venues/{{id}}"
      data-body='{"status":"active"}'>Restore</button>
    {{/ifeq}}
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm venues-delete"
      data-method="DELETE" data-post="/admin/venues/{{id}}"
      data-confirm="Delete this venue?">Delete</button>
  </div>
</div>
{{else}}
<p class="venues-empty" style="opacity:0.7;">No venues yet.</p>
{{/each}}
''',
  'client_manager': '''
<div data-detail-scope>
  {{#if providers}}
  <select data-set="pid" data-refresh
    style="width:100%;margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">
    {{#each providers}}<option value="{{id}}">{{name}}</option>{{/each}}
  </select>
  {{else}}
  <p class="client-manager-note" style="opacity:0.7;">No booking provider yet — finish setup to manage clients.</p>
  {{/if}}

  {{#each clients.clients}}
  <div class="client-manager-row" style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">
    <div style="flex:1;min-width:0;">
      <div style="font-size:0.9rem;font-weight:600;">{{name}}</div>
      <div style="font-size:0.72rem;opacity:0.65;">
        {{appointments}} appts · last {{last_visit_label}} · next {{next_visit_label}}
      </div>
    </div>
    <span style="font-size:0.7rem;padding:1px 6px;border-radius:8px;border:1px solid rgba(128,128,128,0.4);opacity:0.8;">
      {{#ifeq intake_status submitted}}intake ✓{{else}}{{intake_status}}{{/ifeq}}
    </span>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
      data-detail="/booking/admin/intake?provider_id={{pid}}&client_user_id={{client_user_id}}">Intake</button>
  </div>
  {{else}}
  {{#if providers}}<p class="client-manager-note" style="opacity:0.7;">No clients yet.</p>{{/if}}
  {{/each}}

  <div data-detail-out style="margin-top:12px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;display:none;"></div>
</div>
''',
  'booking_manager': '''
{{#if providers}}
<select data-set="pid" data-refresh
  style="width:100%;margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">
  {{#each providers}}<option value="{{id}}">{{name}}</option>{{/each}}
</select>
{{else}}
<p class="booking-manager-note" style="opacity:0.7;">No booking provider yet — finish setup to start taking appointments.</p>
{{/if}}

{{#each appointments.appointments}}
<div class="booking-manager-row" style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">
  <div style="min-width:110px;font-size:0.85rem;">{{when_label}}</div>
  <div style="flex:1;min-width:0;">
    <div style="font-size:0.9rem;font-weight:600;">{{client_name}} · {{service_name}}</div>
    <div style="font-size:0.72rem;opacity:0.65;">{{status}}{{#if intake_label}} · {{intake_label}}{{/if}}</div>
  </div>
  {{#ifeq status booked}}
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"
    data-body='{"status":"confirmed"}'>Confirm</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"
    data-body='{"status":"completed"}'>Complete</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"
    data-body='{"status":"no_show"}'>No-show</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"
    data-body='{"status":"cancelled"}'>Cancel</button>
  {{/ifeq}}
  {{#ifeq status confirmed}}
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"
    data-body='{"status":"completed"}'>Complete</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"
    data-body='{"status":"no_show"}'>No-show</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"
    data-body='{"status":"cancelled"}'>Cancel</button>
  {{/ifeq}}
  {{#ifeq intake_status required}}
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="PATCH" data-post="/booking/admin/appointments/{{id}}"
    data-body='{"intake_status":"waived"}'>Waive intake</button>
  {{/ifeq}}
</div>
{{else}}
{{#if providers}}<p class="booking-manager-note" style="opacity:0.7;">No appointments scheduled.</p>{{/if}}
{{/each}}
''',
  'documents': '''
{{#if providers}}
<div style="display:flex;gap:6px;margin-bottom:8px;flex-wrap:wrap;">
  <select data-set="pid" data-refresh
    style="flex:1;min-width:120px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">
    {{#each providers}}<option value="{{id}}">{{name}}</option>{{/each}}
  </select>
  <select data-set="cid" data-refresh
    style="flex:1;min-width:120px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">
    <option value="">All clients</option>
    {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}
  </select>
</div>

<details style="margin-bottom:10px;">
  <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">+ Upload</summary>
  <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">
    <input type="file" name="file" data-file="file" style="width:100%;margin-bottom:6px;">
    <input type="text" name="title" placeholder="Title (defaults to filename)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
    <select name="client_user_id" style="width:100%;margin-bottom:6px;">
      <option value="">Practice-wide (all clients)</option>
      {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}
    </select>
    <label style="font-size:0.8rem;display:flex;gap:6px;align-items:center;margin-bottom:8px;">
      <input type="checkbox" name="shared_with_client"> Share with client
    </label>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-upload="/booking/admin/documents">Upload</button>
  </div>
</details>
{{else}}
<p class="documents-note" style="opacity:0.7;">No booking provider yet — finish setup to manage documents.</p>
{{/if}}

{{#each documents.documents}}
<div class="documents-row" data-form style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">
  <div style="flex:1;min-width:0;">
    <div style="font-size:0.85rem;font-weight:600;">{{title}}</div>
    <div style="font-size:0.72rem;opacity:0.65;">
      {{filename}} · {{size_label}} · {{#if client_name}}{{client_name}}{{else}}practice-wide{{/if}}
    </div>
  </div>
  <label title="Share with client" style="display:flex;align-items:center;">
    <input type="checkbox" name="shared_with_client" {{#if shared_with_client}}checked{{/if}}>
  </label>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="PUT" data-collect data-post="/booking/admin/documents/{{id}}">Save</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-download="/booking/documents/{{id}}/download"
    data-download-as="{{filename}}">Download</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
    data-method="DELETE" data-post="/booking/documents/{{id}}"
    data-confirm="Delete this document?">Delete</button>
</div>
{{else}}
{{#if providers}}<p class="documents-note" style="opacity:0.7;">No documents yet.</p>{{/if}}
{{/each}}
''',
  'music_manager': '''
<div data-tab="tracks" class="tendrilmesh-btn tendrilmesh-btn-sm" style="cursor:pointer;">Tracks</div>
<div data-tab="milestones" class="tendrilmesh-btn tendrilmesh-btn-sm" style="cursor:pointer;">Milestones</div>
<div data-tab="links" class="tendrilmesh-btn tendrilmesh-btn-sm" style="cursor:pointer;">Song ↔ Project</div>

<div data-tab-pane="tracks" style="display:none;">
  <div data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">
    <input name="song_slug" placeholder="song slug *" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <input name="name" placeholder="track name" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <input name="track_type" placeholder="type (master/stem/mixdown/alternate)" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <input name="url" placeholder="file URL / path *" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <input name="meta" placeholder="duration,bpm,key (e.g. 3:45,120,Amin)" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/song-tracks">Add track</button>
  </div>
  {{#each tracks.data}}
  <div class="music-manager-row" style="padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">
    <div style="font-size:0.85rem;font-weight:600;">{{song_slug}} — {{#if name}}{{name}}{{else}}{{track_type}}{{/if}}</div>
    <div style="font-size:0.72rem;opacity:0.65;">
      {{track_type}}{{#if duration}} · {{duration}}{{/if}}{{#if bpm}} · {{bpm}} bpm{{/if}}{{#if key}} · {{key}}{{/if}}{{#if status}} · {{status}}{{/if}}
    </div>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;"
      data-method="DELETE" data-post="/admin/song-tracks/{{id}}"
      data-confirm="Delete this track?">Delete</button>
  </div>
  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No tracks yet.</p>{{/each}}
</div>

<div data-tab-pane="milestones" style="display:none;">
  <div data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">
    <input name="project_slug" placeholder="project slug *" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <input name="title" placeholder="title *" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <input name="due_date" placeholder="due date (YYYY-MM-DD)" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-body='{"status":"pending"}' data-collect data-post="/admin/milestones">Add milestone</button>
  </div>
  {{#each milestones.data}}
  <div class="music-manager-row" style="padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">
    <div style="font-size:0.85rem;font-weight:600;">{{project_slug}} — {{title}}</div>
    <div style="font-size:0.72rem;opacity:0.65;">
      {{#if due_date}}{{due_date}}{{/if}}{{#if status}} · {{status}}{{/if}}
    </div>
    <div style="display:flex;gap:6px;margin-top:4px;">
      {{#ifeq status pending}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
        data-method="PUT" data-post="/admin/milestones/{{id}}"
        data-body='{"status":"in_progress"}'>→ in_progress</button>
      {{/ifeq}}
      {{#ifeq status in_progress}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
        data-method="PUT" data-post="/admin/milestones/{{id}}"
        data-body='{"status":"complete"}'>→ complete</button>
      {{/ifeq}}
      {{#ifeq status complete}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
        data-method="PUT" data-post="/admin/milestones/{{id}}"
        data-body='{"status":"pending"}'>→ pending</button>
      {{/ifeq}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;"
        data-method="DELETE" data-post="/admin/milestones/{{id}}"
        data-confirm="Delete this milestone?">Delete</button>
    </div>
  </div>
  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No milestones yet.</p>{{/each}}
</div>

<div data-tab-pane="links" style="display:none;">
  <div data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">
    <input name="song_slug" placeholder="song slug *" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <input name="project_slug" placeholder="project slug *" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <input name="role" placeholder="role (single/b-side/demo)" class="tendrilmesh-input" style="padding:5px 8px;font-size:0.8rem;min-width:0;">
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/song-projects">Link</button>
  </div>
  {{#each links.data}}
  <div class="music-manager-row" style="display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">
    <div style="flex:1;min-width:0;">
      <div style="font-size:0.85rem;font-weight:600;">{{song_slug}} ↔ {{project_slug}}</div>
      {{#if role}}<div style="font-size:0.72rem;opacity:0.65;">{{role}}</div>{{/if}}
    </div>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;"
      data-method="DELETE" data-confirm="Unlink this song and project?"
      data-post="/admin/song-projects?song_slug={{song_slug}}&project_slug={{project_slug}}">Unlink</button>
  </div>
  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No song-project links yet.</p>{{/each}}
</div>
''',
  'user_management': '''
<div data-detail-scope>
  <div style="display:flex;gap:8px;align-items:center;padding:4px 0 10px;">
    <input type="search" data-set="q" data-refresh autocomplete="off" placeholder="Search…"
      style="flex:1;padding:6px 10px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">
    <select data-set="role" data-refresh
      style="padding:6px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">
      <option value="">All roles</option>
      {{#each users.assignable_roles}}<option value="{{.}}">{{.}}</option>{{/each}}
    </select>
  </div>

  <table class="data-table" style="width:100%;border-collapse:collapse;font-size:0.85rem;">
    <thead>
      <tr style="text-align:left;opacity:0.7;">
        <th style="padding:4px 6px;">ID</th><th style="padding:4px 6px;">Name</th>
        <th style="padding:4px 6px;">Email</th><th style="padding:4px 6px;">Role</th>
        <th style="padding:4px 6px;">Org tier</th>
        <th style="padding:4px 6px;">Actions</th>
      </tr>
    </thead>
    <tbody>
      {{#each users.data}}
      <tr style="border-top:1px solid rgba(128,128,128,0.12);">
        <td style="padding:6px;">{{id}}</td>
        <td style="padding:6px;">{{name}}</td>
        <td style="padding:6px;">{{email}}</td>
        <td style="padding:6px;" data-form>
          <div style="display:flex;gap:4px;align-items:center;">
            <select name="role" style="padding:3px 6px;font-size:0.8rem;">
              {{#each role_options}}<option value="{{value}}" {{#if selected}}selected{{/if}}>{{value}}</option>{{/each}}
            </select>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
              data-method="PUT" data-collect data-post="/users/{{id}}/role">Set</button>
          </div>
        </td>
        <td style="padding:6px;" data-form>
          <div style="display:flex;gap:4px;align-items:center;">
            <select name="org_tier" style="padding:3px 6px;font-size:0.8rem;">
              {{#each tier_options}}<option value="{{value}}" {{#if selected}}selected{{/if}}>{{label}}</option>{{/each}}
            </select>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
              data-method="PUT" data-collect data-post="/users/{{id}}/tier">Set</button>
          </div>
        </td>
        <td style="padding:6px;">
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" title="View permissions"
            data-detail="/users/{{id}}/permissions">🔑</button>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
            data-method="PUT" data-prompt="Permissions for {{email}} (comma-separated):"
            data-prompt-field="permissions" data-post="/users/{{id}}/permissions">Perms</button>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" title="Grant badge"
            data-method="PUT" data-prompt="Badge to grant {{email}}:"
            data-prompt-field="badge" data-post="/users/{{id}}/badges">Badge</button>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" title="Revoke badge"
            data-method="DELETE" data-prompt="Badge to revoke from {{email}}:"
            data-prompt-field="badge" data-post="/users/{{id}}/badges">Revoke</button>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;"
            data-method="DELETE" data-post="/users/{{id}}"
            data-confirm="Delete user {{email}}?">Delete</button>
        </td>
      </tr>
      {{else}}<tr><td colspan="6" style="padding:12px;opacity:0.7;">No users match the current filters.</td></tr>{{/each}}
    </tbody>
  </table>

  <div data-detail-out style="margin-top:10px;display:none;"></div>

  <details style="margin-top:14px;">
    <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">+ Add User</summary>
    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;display:flex;gap:6px;flex-wrap:wrap;">
      <input name="name" placeholder="Name *" required style="padding:5px 8px;font-size:0.8rem;min-width:140px;">
      <input name="email" type="email" autocomplete="off" placeholder="Email *" required style="padding:5px 8px;font-size:0.8rem;min-width:180px;">
      <input name="password" type="password" autocomplete="new-password" placeholder="Password *" required style="padding:5px 8px;font-size:0.8rem;min-width:140px;">
      <input name="password_confirmation" type="password" autocomplete="new-password" placeholder="Confirm password *" required style="padding:5px 8px;font-size:0.8rem;min-width:140px;">
      <select name="role" style="padding:5px 8px;font-size:0.8rem;">
        {{#each users.assignable_roles}}<option value="{{.}}">{{.}}</option>{{/each}}
      </select>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/users">Create</button>
    </div>
  </details>
</div>
''',
  'network_users': '''
<div>
  <div style="display:flex;gap:8px;align-items:center;padding:4px 0 10px;flex-wrap:wrap;">
    <input type="search" data-set="q" data-refresh autocomplete="off" placeholder="Search…"
      style="flex:1;min-width:160px;padding:6px 10px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">
    <select data-set="node_id" data-refresh
      style="padding:6px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">
      <option value="">All nodes</option>
      {{#each nodes.nodes}}<option value="{{id}}">{{display_name}}</option>{{/each}}
    </select>
    <select data-set="developer" data-refresh
      style="padding:6px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.85rem;">
      <option value="">All users</option>
      <option value="1">Developers</option>
      <option value="0">Non-developers</option>
    </select>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
      data-method="POST" data-post="/admin/network/users/sync"
      data-confirm="Sync the user directory from all reachable nodes?">⟳ Sync now</button>
  </div>

  <table class="data-table" style="width:100%;border-collapse:collapse;font-size:0.85rem;">
    <thead>
      <tr style="text-align:left;opacity:0.7;">
        <th style="padding:4px 6px;">Node</th><th style="padding:4px 6px;">Name</th>
        <th style="padding:4px 6px;">Email</th><th style="padding:4px 6px;">Role</th>
        <th style="padding:4px 6px;">Developer</th><th style="padding:4px 6px;">Last active</th>
        <th style="padding:4px 6px;">Actions</th>
      </tr>
    </thead>
    <tbody>
      {{#each users.data}}
      <tr style="border-top:1px solid rgba(128,128,128,0.12);">
        <td style="padding:6px;">{{node.display_name}}</td>
        <td style="padding:6px;">{{name}}</td>
        <td style="padding:6px;">{{email}}</td>
        <td style="padding:6px;">
          <select data-change-post="/admin/network/users/{{id}}/role" data-change-field="role"
            style="padding:3px 6px;font-size:0.8rem;">
            <option value="user" {{#ifeq role user}}selected{{/ifeq}}>user</option>
            <option value="admin" {{#ifeq role admin}}selected{{/ifeq}}>admin</option>
          </select>
        </td>
        <td style="padding:6px;">
          <select data-change-post="/admin/network/users/{{id}}/developer" data-change-field="is_developer"
            style="padding:3px 6px;font-size:0.8rem;">
            {{#if is_developer}}
            <option value="1" selected>Developer</option><option value="0">User</option>
            {{else}}
            <option value="0" selected>User</option><option value="1">Developer</option>
            {{/if}}
          </select>
        </td>
        <td style="padding:6px;font-size:0.8rem;opacity:0.8;">{{last_activity}}</td>
        <td style="padding:6px;">
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
            data-method="POST"
            data-prompt="New password for {{email}} on {{node.display_name}} (min 8 chars):"
            data-prompt-field="password"
            data-post="/admin/network/users/{{id}}/reset-password"
            data-confirm="Reset {{email}}'s password? They will be signed out everywhere.">Reset</button>
        </td>
      </tr>
      {{else}}<tr><td colspan="7" style="padding:12px;opacity:0.7;">No network users yet — run “Sync now” or wait for the hourly sync.</td></tr>{{/each}}
    </tbody>
  </table>
  <div style="margin-top:8px;font-size:0.75rem;opacity:0.6;">
    Directory mirrors remote_admin nodes — credentials stay on each node; role and password actions are proxied to the user's home node.
  </div>
</div>
''',
  'profile': '''
<div data-form>
  {{#each schema.profile_fields}}
    {{#ifeq type image}}
    <div style="margin-bottom:14px;text-align:center;">
      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>
      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:6px;">{{description}}</div>{{/if}}
      <img src="{{#if user.avatar_url}}{{user.avatar_url}}{{else}}/assets/user/blank_avatar.jpg{{/if}}"
        style="width:100px;height:100px;object-fit:cover;border-radius:4px;margin-bottom:8px;">
      <div style="display:flex;gap:6px;justify-content:center;flex-wrap:wrap;">
        {{#if user.avatar_url}}
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;"
          data-method="DELETE" data-post="/profile/avatar">Remove Avatar</button>
        {{/if}}
        <details style="display:inline-block;">
          <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">Upload New Avatar</summary>
          <div style="margin-top:6px;">
            <input type="file" name="avatar" data-file="avatar" accept="image/*" style="font-size:0.8rem;">
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-upload="/profile/avatar">Upload</button>
          </div>
        </details>
        <details style="display:inline-block;">
          <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">Choose from Existing</summary>
          <div style="margin-top:6px;display:flex;gap:6px;flex-wrap:wrap;">
            {{#each assets}}
            <div style="text-align:center;">
              <img src="{{url}}" style="width:48px;height:48px;object-fit:cover;border-radius:4px;display:block;">
              <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
                data-method="POST" data-post="/profile/avatar/set"
                data-body='{"asset_id":{{id}}}'>Use</button>
            </div>
            {{else}}<span style="font-size:0.8rem;opacity:0.6;">No image assets found.</span>{{/each}}
          </div>
        </details>
      </div>
    </div>
    {{else}}
    {{#ifeq type textarea}}
    <div style="margin-bottom:12px;">
      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>
      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}
      <textarea name="{{name}}" class="tendrilmesh-input"
        style="width:100%;min-height:80px;box-sizing:border-box;"{{#if maxLength}} maxlength="{{maxLength}}"{{/if}}>{{value}}</textarea>
    </div>
    {{else}}
    {{#ifeq type url}}
    <div style="margin-bottom:12px;">
      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>
      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}
      <input type="url" name="{{name}}" value="{{value}}" class="tendrilmesh-input" style="width:100%;box-sizing:border-box;">
    </div>
    {{else}}
    {{#ifeq type email}}
    <div style="margin-bottom:12px;">
      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>
      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}
      <input type="email" name="{{name}}" value="{{value}}" class="tendrilmesh-input" style="width:100%;box-sizing:border-box;">
    </div>
    {{else}}
    <div style="margin-bottom:12px;">
      <label style="display:block;margin-bottom:4px;">{{label}}{{#if required}} *{{/if}}</label>
      {{#if description}}<div style="font-size:0.72rem;opacity:0.6;margin-bottom:4px;">{{description}}</div>{{/if}}
      <input type="text" name="{{name}}" value="{{value}}" class="tendrilmesh-input" style="width:100%;box-sizing:border-box;">
    </div>
    {{/ifeq}}
    {{/ifeq}}
    {{/ifeq}}
    {{/ifeq}}
  {{/each}}

  <div style="margin-bottom:12px;">
    <label style="display:block;margin-bottom:4px;">Name *</label>
    <input type="text" name="name" value="{{user.name}}" required class="tendrilmesh-input" style="width:100%;box-sizing:border-box;">
  </div>
  <div style="margin-bottom:12px;">
    <label style="display:block;margin-bottom:4px;">Email *</label>
    <input type="email" name="email" value="{{user.email}}" required class="tendrilmesh-input" style="width:100%;box-sizing:border-box;">
  </div>
  <div style="margin-bottom:12px;">
    <label style="display:block;margin-bottom:4px;">New password (leave blank to keep)</label>
    <input type="password" name="password" autocomplete="new-password" class="tendrilmesh-input" style="width:100%;box-sizing:border-box;">
  </div>
  <div style="margin-bottom:12px;">
    <label style="display:block;margin-bottom:4px;">Confirm new password</label>
    <input type="password" name="password_confirmation" autocomplete="new-password" class="tendrilmesh-input" style="width:100%;box-sizing:border-box;">
  </div>

  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect
    data-method="PUT" data-post="/auth/profile">Save Profile</button>
</div>
''',
  'commerce_admin': '''
<div data-tab="orders" class="tendrilmesh-btn tendrilmesh-btn-sm" style="cursor:pointer;">Orders</div>
<div data-tab="donations" class="tendrilmesh-btn tendrilmesh-btn-sm" style="cursor:pointer;">Donations</div>
<div data-tab="settings" class="tendrilmesh-btn tendrilmesh-btn-sm" style="cursor:pointer;">Payment links</div>

<div data-tab-pane="orders" style="display:none;">
  <select data-set="sale_status" data-refresh
    style="margin-bottom:8px;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">
    <option value="">All statuses</option>
    <option value="pending">pending</option>
    <option value="paid">paid</option>
    <option value="fulfilled">fulfilled</option>
    <option value="refunded">refunded</option>
  </select>
  {{#each sales.data}}
  <div class="commerce-admin-row" data-form style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">
    <div style="display:flex;justify-content:space-between;">
      <strong style="font-size:0.85rem;">{{merch_slug}} ×{{quantity}}</strong>
      <span style="font-size:0.85rem;">{{total_label}}</span>
    </div>
    <div style="font-size:0.72rem;opacity:0.65;">
      {{#if customer_info.name}}{{customer_info.name}}{{else}}Customer{{/if}}{{#if customer_info.email}} &lt;{{customer_info.email}}&gt;{{/if}}
      · {{status}} · {{fulfillment_status}}{{#if sale_date}} · {{sale_date}}{{/if}}
    </div>
    <div style="display:flex;gap:6px;margin-top:4px;align-items:center;">
      <select name="status" style="padding:3px 6px;font-size:0.8rem;">
        <option value="pending"{{#ifeq status pending}} selected{{/ifeq}}>pending</option>
        <option value="paid"{{#ifeq status paid}} selected{{/ifeq}}>paid</option>
        <option value="refunded"{{#ifeq status refunded}} selected{{/ifeq}}>refunded</option>
        <option value="cancelled"{{#ifeq status cancelled}} selected{{/ifeq}}>cancelled</option>
      </select>
      <select name="fulfillment_status" style="padding:3px 6px;font-size:0.8rem;">
        <option value="unfulfilled"{{#ifeq fulfillment_status unfulfilled}} selected{{/ifeq}}>unfulfilled</option>
        <option value="fulfilled"{{#ifeq fulfillment_status fulfilled}} selected{{/ifeq}}>fulfilled</option>
        <option value="shipped"{{#ifeq fulfillment_status shipped}} selected{{/ifeq}}>shipped</option>
      </select>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect
        data-method="PUT" data-post="/admin/merch-sales/{{id}}">Save</button>
    </div>
  </div>
  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No merch orders yet.</p>{{/each}}
</div>

<div data-tab-pane="donations" style="display:none;">
  {{#each donations.data}}
  <div class="commerce-admin-row" style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">
    <div style="display:flex;justify-content:space-between;">
      <strong style="font-size:0.85rem;">{{amount_label}}</strong>
      <span style="font-size:0.8rem;opacity:0.8;">{{#if acknowledged}}acknowledged{{else}}new{{/if}}</span>
    </div>
    <div style="font-size:0.72rem;opacity:0.65;">
      {{#if donor_info.name}}{{donor_info.name}}{{else}}Anonymous{{/if}}
      · {{payment_method}} · {{status}}{{#if message}} — {{message}}{{/if}}
    </div>
    {{#if acknowledged}}{{else}}
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="margin-top:4px;"
      data-method="PUT" data-post="/admin/donations/{{id}}"
      data-body='{"acknowledge":true}'>Acknowledge</button>
    {{/if}}
  </div>
  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No donations yet.</p>{{/each}}
</div>

<div data-tab-pane="settings" style="display:none;">
  <p style="font-size:0.78rem;opacity:0.65;margin:0 0 10px;">
    Checkout links used for donations and products without their own URL.
  </p>
  {{#each settings.data}}
  <div class="commerce-admin-row" data-form style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">
    <input type="hidden" name="platform" value="{{platform}}">
    <strong style="font-size:0.85rem;">{{platform}}</strong>
    <div style="display:flex;gap:6px;margin-top:4px;align-items:center;">
      <input type="text" name="checkout_url" placeholder="https://… checkout URL"
        value="{{config.checkout_url}}"
        style="flex:1;padding:5px 8px;font-size:0.8rem;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;">
      <label style="font-size:0.78rem;display:flex;gap:4px;align-items:center;white-space:nowrap;">
        <input type="checkbox" name="is_active"{{#if is_active}} checked{{/if}}> active
      </label>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect
        data-method="PUT" data-post="/admin/payment-settings">Save</button>
    </div>
  </div>
  {{else}}<p style="opacity:0.7;font-size:0.85rem;">No payment settings configured.</p>{{/each}}
</div>
''',
  'treatment_notes': '''
{{#if providers}}
<div style="display:flex;gap:6px;margin-bottom:8px;">
  <select data-set="cf" data-refresh
    style="flex:1;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">
    <option value="">All clients</option>
    {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}
  </select>
</div>

<details style="margin-bottom:10px;">
  <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">+ Note</summary>
  <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">
    <select name="client_user_id" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;">
      <option value="">Select client…</option>
      {{#each clients.clients}}<option value="{{client_user_id}}">{{name}}</option>{{/each}}
    </select>
    <select name="appointment_id" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;">
      <option value="">No linked appointment</option>
      {{#each appointments.appointments}}<option value="{{id}}">{{when_label}} · {{client_name}}</option>{{/each}}
    </select>
    <textarea name="body" rows="4" placeholder="Session notes…"
      style="width:100%;box-sizing:border-box;margin-bottom:6px;padding:6px 8px;font-size:0.85rem;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;"></textarea>
    <select name="visibility" style="width:100%;margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">
      <option value="practitioner">Practitioner only</option>
      <option value="client_summary">Share summary with client</option>
    </select>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect
      data-post="/booking/admin/notes">Save note</button>
  </div>
</details>
{{else}}
<p style="opacity:0.7;font-size:0.85rem;">No booking provider yet — finish setup to start taking notes.</p>
{{/if}}

{{#each notes.notes}}
<div class="treatment-notes-row" style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">
  <div style="display:flex;align-items:center;gap:8px;margin-bottom:4px;">
    <span style="font-weight:600;font-size:0.85rem;">{{client_name}}</span>
    <span style="font-size:0.75rem;opacity:0.6;">{{created_label}}</span>
    <span style="font-size:0.7rem;padding:1px 6px;border-radius:8px;border:1px solid rgba(128,128,128,0.4);opacity:0.8;">
      {{#ifeq visibility client_summary}}shared{{else}}private{{/ifeq}}
    </span>
    <span style="flex:1;"></span>
    <details style="display:inline-block;">
      <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">Edit</summary>
      <div data-form style="margin-top:6px;padding:8px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">
        <textarea name="body" rows="4"
          style="width:100%;box-sizing:border-box;margin-bottom:6px;padding:6px 8px;font-size:0.85rem;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;">{{body}}</textarea>
        <select name="visibility" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;">
          <option value="practitioner"{{#ifeq visibility practitioner}} selected{{/ifeq}}>Practitioner only</option>
          <option value="client_summary"{{#ifeq visibility client_summary}} selected{{/ifeq}}>Share summary with client</option>
        </select>
        <select name="appointment_id" style="width:100%;margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">
          {{#each appointment_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{label}}</option>{{/each}}
        </select>
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect
          data-method="PUT" data-post="/booking/admin/notes/{{id}}">Update note</button>
      </div>
    </details>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;"
      data-method="DELETE" data-post="/booking/admin/notes/{{id}}"
      data-confirm="Delete this note?">Delete</button>
  </div>
  <div style="font-size:0.85rem;white-space:pre-wrap;">{{body}}</div>
</div>
{{else}}
{{#if providers}}<p style="opacity:0.7;font-size:0.85rem;">No treatment notes yet.</p>{{/if}}
{{/each}}
''',

  'site_configurator': '''
<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  <div data-tab-bar style="display:flex;gap:12px;padding:10px 16px;border-bottom:1px solid var(--border,#e9ecef);">
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-tab="pages">Pages and Routes</button>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-tab="users">User configuration</button>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-tab="website">Website configuration</button>
    <span style="flex:1"></span>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-refresh>↻ Refresh</button>
  </div>

  <div data-tab-pane="pages" style="flex:1;overflow:hidden;">
   <div style="display:flex;height:100%;">
    {{#if ws.page}}
    <div style="width:220px;border-right:1px solid var(--border,#e9ecef);overflow-y:auto;padding:12px;">
      <div style="font-weight:600;margin-bottom:8px;">Pages</div>
      {{#each ws.pages}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="page={{slug}}" style="display:block;width:100%;text-align:left;margin-bottom:4px;{{#ifeq selected true}}font-weight:700;{{/ifeq}}">{{title}}</button>
      {{/each}}
    </div>
    <div style="flex:1;overflow-y:auto;padding:16px;">
      <h3 style="margin:0 0 12px 0;">Active Layout: {{ws.route}}</h3>
      <div style="display:flex;flex-direction:column;gap:8px;margin-bottom:16px;">
        {{#each ws.sections}}
        <div style="display:flex;justify-content:space-between;align-items:center;border:1px solid rgba(128,128,128,0.2);border-radius:6px;padding:10px 12px;">
          <div>
            <strong>🧩 {{type}}</strong>
            <small style="color:#64748b;display:block;">ID: {{id}}{{#if preview}} — {{preview}}{{/if}}</small>
          </div>
          <div style="display:flex;gap:6px;align-items:center;">
            {{#if editor}}
            <details style="position:relative;">
              <summary style="cursor:pointer;font-size:0.75rem;opacity:0.8;list-style:none;">✏️ Edit content</summary>
              <div style="position:absolute;right:0;top:100%;z-index:6;background:var(--tendrilmesh-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:12px;width:340px;max-height:60vh;overflow-y:auto;">
                <div style="font-size:0.78rem;font-weight:600;margin-bottom:8px;">Edit content — {{editor.type}}</div>
                <form data-form style="display:flex;flex-direction:column;gap:8px;">
                  {{#ifeq editor.method POST}}
                  <input type="hidden" name="page_slug" value="{{ws.page}}">
                  <input type="hidden" name="section_id" value="{{id}}">
                  <input type="hidden" name="type" value="{{type}}">
                  <input type="hidden" name="status" value="published">
                  <input type="hidden" name="share_scope" value="public">
                  {{/ifeq}}
                  {{#each editor.fields}}
                  {{#ifeq input textarea}}
                  <label style="font-size:0.72rem;">{{label}}<textarea name="{{key}}" rows="3" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.78rem;">{{value}}</textarea></label>
                  {{else}}
                  {{#ifeq input checkbox}}
                  <label style="font-size:0.72rem;display:flex;gap:6px;align-items:center;"><input type="checkbox" name="{{key}}" {{#ifeq value 1}}checked{{/ifeq}}> {{label}}</label>
                  {{else}}
                  <label style="font-size:0.72rem;">{{label}}<input type="{{input}}" name="{{key}}" value="{{value}}" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.78rem;"></label>
                  {{/ifeq}}
                  {{/ifeq}}
                  {{/each}}
                  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="{{editor.save_url}}" data-method="{{editor.method}}">Save content</button>
                </form>
              </div>
            </details>
            {{/if}}
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/pages/{{ws.page}}/sections/{{id}}" data-confirm="Delete this section?">❌</button>
          </div>
        </div>
        {{/each}}
      </div>
      <div data-drop-post="/admin/page-workspace/sections" data-drop-body='{"page":"{{page}}"}' style="border:2px dashed var(--accent,#2b9348);border-radius:6px;padding:24px;text-align:center;">
        <strong>(+) Drag element from palette here</strong> to append to page mapping.
      </div>
    </div>
    <div style="width:260px;border-left:1px solid var(--border,#e9ecef);overflow-y:auto;padding:12px;">
      <div style="font-weight:600;margin-bottom:8px;">Component Palette</div>
      {{#each palette.components}}
      <div draggable="true" data-drag-type="{{type}}" style="padding:10px;margin-bottom:8px;border:1px solid rgba(128,128,128,0.2);border-radius:6px;cursor:grab;">
        <strong style="display:block;font-size:0.8rem;">{{label}}</strong>
        <small style="color:#64748b;">{{desc}}</small>
      </div>
      {{/each}}
    </div>
    {{else}}
    <div style="padding:24px;opacity:0.6;">Loading workspace…</div>
    {{/if}}
   </div>
  </div>

  <div data-tab-pane="users" style="flex:1;overflow-y:auto;padding:16px;display:none;">
    <h3 style="margin:0 0 12px 0;">👥 User organization</h3>
    <div style="font-size:0.8rem;opacity:0.7;margin-bottom:12px;">Organize users into departments, teams, and design groups.</div>

    <details style="margin-bottom:14px;">
      <summary style="cursor:pointer;font-size:0.82rem;opacity:0.85;">+ New organization unit</summary>
      <form data-form style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-top:8px;">
        <input name="name" type="text" placeholder="Name" style="padding:5px 8px;font-size:0.8rem;">
        <select name="type" style="padding:5px 8px;font-size:0.8rem;">
          <option value="department">department</option>
          <option value="team">team</option>
          <option value="group">group</option>
        </select>
        <input name="description" type="text" placeholder="Description (optional)" style="padding:5px 8px;font-size:0.8rem;">
        <select name="parent_id" style="padding:5px 8px;font-size:0.8rem;">
          <option value="">No parent</option>
          {{#each orgs.organization_units}}<option value="{{id}}">{{name}}</option>{{/each}}
        </select>
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/organization-units">Create</button>
      </form>
    </details>

    {{#each orgs.organization_units}}
    <div style="border:1px solid rgba(128,128,128,0.2);border-radius:6px;padding:12px;margin-bottom:10px;">
      <div style="display:flex;justify-content:space-between;align-items:center;">
        <div>
          <strong>{{name}}</strong>
          <small style="color:#64748b;display:block;">{{type}} · {{members_count}} member(s){{#if parent_name}} · under {{parent_name}}{{/if}}</small>
        </div>
        <div style="display:flex;gap:6px;">
          <details style="position:relative;">
            <summary style="cursor:pointer;font-size:0.75rem;opacity:0.8;list-style:none;">Members</summary>
            <div style="position:absolute;right:0;top:100%;z-index:6;background:var(--tendrilmesh-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:12px;width:360px;">
              <div style="font-size:0.78rem;font-weight:600;margin-bottom:8px;">Members</div>
              {{#each member_rows}}
              <div style="display:flex;justify-content:space-between;align-items:center;padding:4px 0;font-size:0.78rem;">
                <span>{{name}} <small style="opacity:0.6;">{{email}}{{#if title}} · {{title}}{{/if}}</small></span>
                <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="{{remove_url}}" data-confirm="Remove this member?">✕</button>
              </div>
              {{else}}
              <div style="font-size:0.75rem;opacity:0.6;">No members yet.</div>
              {{/each}}
              <form data-form style="display:flex;gap:6px;align-items:center;margin-top:8px;">
                <select name="user_id" style="flex:1;font-size:0.75rem;padding:4px 6px;">
                  {{#each member_options}}<option value="{{value}}">{{label}}</option>{{/each}}
                </select>
                <input name="title" type="text" placeholder="Title" style="width:90px;font-size:0.75rem;padding:4px 6px;">
                <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/organization-units/{{id}}/members">Add</button>
              </form>
            </div>
          </details>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/organization-units/{{id}}" data-confirm="Delete this organization unit?">🗑</button>
        </div>
      </div>
    </div>
    {{else}}
    <div style="font-size:0.8rem;opacity:0.6;">No organization units yet.</div>
    {{/each}}
  </div>

  <div data-tab-pane="website" style="flex:1;overflow-y:auto;padding:16px;display:none;">
    <h3 style="margin:0 0 16px 0;">⚙️ General settings</h3>
    <form data-form style="display:flex;flex-direction:column;gap:10px;max-width:560px;margin-bottom:24px;">
      <label style="font-size:0.78rem;font-weight:600;">Site title<input name="site_title" type="text" value="{{site.site.title}}" style="width:100%;margin-top:3px;padding:6px 8px;font-size:0.82rem;"></label>
      <label style="font-size:0.78rem;font-weight:600;">Site description<textarea name="site_description" rows="3" style="width:100%;margin-top:3px;padding:6px 8px;font-size:0.82rem;">{{site.site.description}}</textarea></label>
      <label style="font-size:0.78rem;font-weight:600;">Theme<input name="site_theme" type="text" value="{{site.site.theme}}" style="width:100%;margin-top:3px;padding:6px 8px;font-size:0.82rem;"></label>
      <div><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/site-config" data-method="PUT">💾 Save general settings</button></div>
    </form>

    <h3 style="margin:0 0 8px 0;padding-top:16px;border-top:1px solid var(--border,#e9ecef);">🎨 Theme &amp; design tokens</h3>
    <div style="font-size:0.75rem;opacity:0.6;margin-bottom:8px;">category.key inputs — saved together.</div>
    <form data-form style="display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:8px;margin-bottom:12px;">
      {{#each tokens.token_rows}}
      <label style="font-size:0.72rem;">{{category}}.{{key}}<input type="text" name="{{dot_key}}" value="{{value}}" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.78rem;"></label>
      {{/each}}
      <div style="grid-column:1/-1;"><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/design-tokens" data-method="PUT">💾 Save design tokens</button></div>
    </form>
  </div>
</div>

''',
  'availability_editor': '''
<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;overflow-y:auto;">
  {{#if grid.week_label}}
  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:6px;">
    <span class="tendrilmesh-widget-title">Availability</span>
    <div style="display:flex;align-items:center;gap:6px;">
      <select name="provider_id" data-set="pid" data-refresh style="font-size:0.8rem;padding:2px 4px;">
        {{#each providers}}
        <option value="{{id}}">{{name}}</option>
        {{/each}}
      </select>
      <span style="font-size:0.8rem;font-weight:600;">{{grid.week_label}}</span>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-refresh>↻</button>
    </div>
  </div>

  <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-bottom:6px;">
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="tool=open">+ Hours</button>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="tool=off">Block</button>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="tool=vacation">Vacation</button>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="tool=">Clear</button>
    <span style="font-size:0.72rem;opacity:0.6;">pick a tool, then drag across a day (vacation: click a day)</span>
  </div>

  <div data-paint-post="/booking/admin/blocks" style="display:flex;gap:4px;margin-bottom:10px;">
    {{#each grid.days}}
    <div style="flex:1;min-width:0;">
      <div style="text-align:center;font-size:0.7rem;font-weight:600;padding:2px 0;{{#ifeq is_today true}}background:rgba(90,140,90,0.25);border-radius:4px;{{/ifeq}}">{{dow_label}}</div>
      <div style="position:relative;height:704px;border:1px solid rgba(128,128,128,0.15);border-radius:4px;overflow:hidden;">
        {{#each cells}}
        <div data-paint data-day="{{day}}" data-min="{{min}}" data-date="{{date}}" style="height:22px;border-bottom:1px solid rgba(128,128,128,0.07);"></div>
        {{/each}}
        {{#each bars}}
        <div class="{{bar_class}}" style="position:absolute;left:2px;right:2px;{{style}}{{#ifeq bar_class avail-off}}background:rgba(200,80,80,0.35);{{else}}background:rgba(90,160,90,0.3);{{/ifeq}}border-radius:3px;font-size:0.62rem;padding:1px 3px;overflow:hidden;white-space:nowrap;{{#ifeq inactive true}}opacity:0.45;{{/ifeq}}">{{text}}</div>
        {{/each}}
      </div>
    </div>
    {{/each}}
  </div>

  <div class="tendrilmesh-widget-title" style="margin-bottom:4px;">Weekly hours</div>
  {{#if grid.weekly_blocks}}
  <div style="display:flex;flex-direction:column;gap:4px;margin-bottom:8px;">
    {{#each grid.weekly_blocks}}
    <div style="display:flex;align-items:center;gap:8px;padding:4px 6px;border:1px solid rgba(128,128,128,0.15);border-radius:4px;font-size:0.78rem;">
      <span style="font-weight:600;min-width:56px;">{{when_label}}</span>
      <span style="opacity:0.75;">{{time_label}}</span>
      <span style="{{#ifeq kind_label Blocked}}color:#c87878;{{else}}color:#5aa05a;{{/ifeq}}font-weight:600;">{{kind_label}}</span>
      <span style="opacity:0.6;flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{skills_label}}</span>
      <span style="opacity:{{#ifeq active true}}1{{else}}0.4{{/ifeq}};">{{#ifeq active true}}active{{else}}inactive{{/ifeq}}</span>
      {{#ifeq active true}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body='{"active":0}'>Deactivate</button>
      {{else}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body='{"active":1}'>Activate</button>
      {{/ifeq}}
      <details style="position:relative;">
        <summary style="cursor:pointer;font-size:0.72rem;opacity:0.7;list-style:none;">edit</summary>
        <form data-form style="position:absolute;right:0;top:100%;z-index:5;background:var(--tendrilmesh-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:8px;display:flex;gap:6px;align-items:center;width:280px;">
          <input name="service_ids" type="text" value="{{service_ids_csv}}" placeholder="service ids, comma-separated (empty = all)" style="flex:1;font-size:0.72rem;padding:4px 6px;">
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="{{edit_url}}" data-method="PUT">Save</button>
        </form>
      </details>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="{{delete_url}}" data-confirm="Delete this availability block?">✕</button>
    </div>
    {{/each}}
  </div>
  {{else}}
  <div style="font-size:0.75rem;opacity:0.6;margin-bottom:8px;">No recurring hours set — clients see no open slots.</div>
  {{/if}}

  <details style="margin-bottom:10px;">
    <summary style="cursor:pointer;font-size:0.78rem;opacity:0.8;">+ Add weekly hours</summary>
    <form data-form style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-top:6px;">
      <input type="hidden" name="provider_id" value="{{grid.provider_id}}">
      <input type="hidden" name="schedule_type" value="weekly">
      <select name="kind" style="font-size:0.78rem;padding:3px 6px;">
        {{#each grid.kinds}}<option value="{{value}}">{{label}}</option>{{/each}}
      </select>
      <select name="weekday" style="font-size:0.78rem;padding:3px 6px;">
        {{#each grid.weekdays}}<option value="{{value}}"{{#ifeq selected true}} selected{{/ifeq}}>{{label}}</option>{{/each}}
      </select>
      <input name="start" type="time" value="09:00" style="font-size:0.78rem;padding:3px 6px;">
      <input name="end" type="time" value="17:00" style="font-size:0.78rem;padding:3px 6px;">
      <select name="service_id" style="font-size:0.78rem;padding:3px 6px;">
        <option value="">All services</option>
        {{#each grid.services}}<option value="{{id}}">{{label}}</option>{{/each}}
      </select>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/booking/admin/blocks">Add</button>
    </form>
  </details>

  <div class="tendrilmesh-widget-title" style="margin-bottom:4px;">Date overrides</div>
  {{#if grid.date_blocks}}
  <div style="display:flex;flex-direction:column;gap:4px;">
    {{#each grid.date_blocks}}
    <div style="display:flex;align-items:center;gap:8px;padding:4px 6px;border:1px solid rgba(128,128,128,0.15);border-radius:4px;font-size:0.78rem;">
      <span style="font-weight:600;min-width:86px;">{{when_label}}</span>
      <span style="opacity:0.75;">{{time_label}}</span>
      <span style="{{#ifeq kind_label Blocked}}color:#c87878;{{else}}color:#5aa05a;{{/ifeq}}font-weight:600;">{{kind_label}}</span>
      <span style="opacity:0.6;flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{skills_label}}</span>
      <span style="opacity:{{#ifeq active true}}1{{else}}0.4{{/ifeq}};">{{#ifeq active true}}active{{else}}inactive{{/ifeq}}</span>
      {{#ifeq active true}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body='{"active":0}'>Deactivate</button>
      {{else}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="{{edit_url}}" data-method="PUT" data-body='{"active":1}'>Activate</button>
      {{/ifeq}}
      <details style="position:relative;">
        <summary style="cursor:pointer;font-size:0.72rem;opacity:0.7;list-style:none;">edit</summary>
        <form data-form style="position:absolute;right:0;top:100%;z-index:5;background:var(--tendrilmesh-bg,#1a1a1a);border:1px solid rgba(128,128,128,0.3);border-radius:6px;padding:8px;display:flex;gap:6px;align-items:center;width:280px;">
          <input name="service_ids" type="text" value="{{service_ids_csv}}" placeholder="service ids, comma-separated (empty = all)" style="flex:1;font-size:0.72rem;padding:4px 6px;">
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="{{edit_url}}" data-method="PUT">Save</button>
        </form>
      </details>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="{{delete_url}}" data-confirm="Delete this availability block?">✕</button>
    </div>
    {{/each}}
  </div>
  {{else}}
  <div style="font-size:0.75rem;opacity:0.6;">No date overrides yet — drag on the grid above to create them.</div>
  {{/if}}
  {{/if}}
</div>

''',
  'schedule_calendar': '''
<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  {{#if schedule.schedule.view}}
  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">
    <div style="display:flex;gap:4px;">
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="view=month" style="opacity:{{#ifeq schedule.schedule.view month}}1{{else}}0.55{{/ifeq}};font-weight:{{#ifeq schedule.schedule.view month}}700{{else}}400{{/ifeq}};">Month</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="view=week" style="opacity:{{#ifeq schedule.schedule.view week}}1{{else}}0.55{{/ifeq}};font-weight:{{#ifeq schedule.schedule.view week}}700{{else}}400{{/ifeq}};">Week</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="view=day" style="opacity:{{#ifeq schedule.schedule.view day}}1{{else}}0.55{{/ifeq}};font-weight:{{#ifeq schedule.schedule.view day}}700{{else}}400{{/ifeq}};">Day</button>
    </div>
    <div style="display:flex;align-items:center;gap:6px;">
      <select name="provider_id" data-set="pid" data-refresh style="font-size:0.8rem;padding:2px 4px;">
        {{#each providers}}
        <option value="{{id}}">{{name}}</option>
        {{/each}}
      </select>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="cursor={{schedule.schedule.prev_cursor}}">‹</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="cursor={{schedule.schedule.today_cursor}};day={{schedule.schedule.today_day}}">Today</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="cursor={{schedule.schedule.next_cursor}}">›</button>
      <span class="tendrilmesh-widget-title" style="margin-left:8px;">{{schedule.schedule.period_label}}</span>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-refresh>↻</button>
    </div>
  </div>

  {{#ifeq schedule.schedule.view month}}
  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;margin-bottom:4px;">
    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Su</div>
    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Mo</div>
    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Tu</div>
    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">We</div>
    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Th</div>
    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Fr</div>
    <div style="text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;">Sa</div>
  </div>
  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;">
    {{#each schedule.schedule.cells}}
    {{#if blank}}<div></div>{{else}}
    <button type="button" data-var="{{#ifeq is_selected true}}day={{else}}day={{date}}{{/ifeq}}" style="{{cell_style}}">
      <span style="{{num_style}}">{{day_num}}</span>
      {{#if count}}<span style="font-size:0.62rem;background:rgba(90,140,90,0.7);color:#fff;border-radius:8px;padding:0 5px;margin-top:2px;">{{count}}</span>{{/if}}
    </button>
    {{/if}}
    {{/each}}
  </div>
  {{/ifeq}}

  {{#ifeq schedule.schedule.view week}}
  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;">
    {{#each schedule.schedule.days}}
    <button type="button" data-var="{{#ifeq is_selected true}}day={{else}}day={{date}}{{/ifeq}}" style="{{header_style}}">
      <span style="font-size:0.62rem;opacity:0.6;">{{weekday_label}}</span>
      <span style="{{num_style}}">{{day_num}}</span>
    </button>
    {{/each}}
  </div>
  <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;">
    {{#each schedule.schedule.days}}
    <div style="position:relative;height:{{cell_height_px}}px;border-left:1px solid rgba(128,128,128,0.15);">
      {{#each bars}}
      <button type="button" data-var="day={{date}}" title="{{bar_title}}" style="{{bar_style}}">{{bar_label}}</button>
      {{/each}}
    </div>
    {{/each}}
  </div>
  {{/ifeq}}

  {{#ifeq schedule.schedule.view day}}
  {{#if schedule.schedule.day_detail}}
  <div style="margin-top:4px;border-top:1px solid rgba(128,128,128,0.25);padding-top:8px;">
    <div style="font-weight:600;font-size:0.85rem;margin-bottom:6px;">{{schedule.schedule.day_detail.title}}</div>
    {{#each schedule.schedule.day_detail.appointments}}
    <div style="display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">
      <div style="min-width:52px;font-size:0.8rem;">{{time_label}}</div>
      <div style="flex:1;font-size:0.8rem;">{{client_name}} · {{service_name}} ({{status}}{{#ifeq intake_label intake pending}} · intake pending{{/ifeq}})</div>
      {{#ifeq status booked}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"confirmed"}'>Confirm</button>
      {{/ifeq}}
      {{#ifeq status confirmed}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"completed"}'>Done</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"no_show"}'>No-show</button>
      {{/ifeq}}
      {{#ifeq status booked}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"cancelled"}'>Cancel</button>
      {{/ifeq}}
      {{#ifeq status confirmed}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"cancelled"}'>Cancel</button>
      {{/ifeq}}
    </div>
    {{else}}
    <p style="padding:8px 0;opacity:0.7;font-size:0.85rem;">No appointments this day.</p>
    {{/each}}
  </div>
  {{/if}}
  {{/ifeq}}

  {{#if schedule.schedule.selected}}
  <div style="margin-top:12px;border-top:1px solid rgba(128,128,128,0.25);padding-top:8px;">
    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:6px;">
      <div style="font-weight:600;font-size:0.85rem;">{{schedule.schedule.selected.title}}</div>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-var="day=">✕</button>
    </div>
    {{#each schedule.schedule.selected.appointments}}
    <div style="display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.12);">
      <div style="min-width:52px;font-size:0.8rem;">{{time_label}}</div>
      <div style="flex:1;font-size:0.8rem;">{{client_name}} · {{service_name}} ({{status}}{{#ifeq intake_label intake pending}} · intake pending{{/ifeq}})</div>
      {{#ifeq status booked}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"confirmed"}'>Confirm</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"completed"}'>Done</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"no_show"}'>No-show</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"cancelled"}'>Cancel</button>
      {{/ifeq}}
      {{#ifeq status confirmed}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"completed"}'>Done</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"no_show"}'>No-show</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/booking/admin/appointments/{{id}}" data-method="PATCH" data-body='{"status":"cancelled"}'>Cancel</button>
      {{/ifeq}}
    </div>
    {{else}}
    <p style="padding:8px 0;opacity:0.7;font-size:0.85rem;">No appointments this day.</p>
    {{/each}}
  </div>
  {{/if}}
  {{else}}
  <p style="padding:8px 0;opacity:0.7;">No booking provider yet — finish setup to see the calendar.</p>
  {{/if}}
</div>
''',

  'timeline_manager': '''
<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">
    <span class="tendrilmesh-widget-title">Timeline</span>
    <div style="display:flex;gap:6px;">
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-refresh>↻</button>
    </div>
  </div>

  <details style="margin-bottom:8px;">
    <summary style="cursor:pointer;font-size:0.8rem;opacity:0.8;">New timeline entry</summary>
    <form data-form style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:8px;">
      <input type="hidden" name="status" value="published">
      <label style="font-size:0.75rem;">Title *<input name="title" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>
      <label style="font-size:0.75rem;">Company / project<input name="company_or_project" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>
      <label style="font-size:0.75rem;">Role<input name="role" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>
      <label style="font-size:0.75rem;">Era<input name="era" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>
      <label style="font-size:0.75rem;">Tagline<input name="tagline" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>
      <label style="font-size:0.75rem;">Tech stack (comma-separated)<input name="tech_stack" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>
      <label style="font-size:0.75rem;">Start date (YYYY-MM-DD)<input name="start_date" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>
      <label style="font-size:0.75rem;">End date (YYYY-MM-DD)<input name="end_date" type="text" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></label>
      <div style="grid-column:1/-1;">
        <label style="font-size:0.75rem;">Description<textarea name="description" rows="3" style="width:100%;margin-top:2px;padding:5px 8px;font-size:0.8rem;"></textarea></label>
      </div>
      <div style="grid-column:1/-1;">
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/timeline-entries">Create entry</button>
      </div>
    </form>
  </details>

  {{#each entries.data}}
  <div style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.12);">
    <div style="display:flex;align-items:baseline;gap:8px;">
      <strong style="font-size:0.9rem;">{{title}}</strong>
      <span style="font-size:0.78rem;opacity:0.65;">{{era_label}}</span>
    </div>
    <div style="font-size:0.8rem;opacity:0.75;margin:2px 0 6px;">{{meta_label}}</div>
    <div style="display:flex;gap:6px;flex-wrap:wrap;">
      {{#ifeq status published}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body='{"status":"draft"}'>Unpublish</button>
      {{else}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body='{"status":"published"}'>Publish</button>
      {{/ifeq}}
      {{#ifeq featured true}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body='{"featured":false}'>Unfeature</button>
      {{else}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/admin/timeline-entries/{{id}}" data-method="PUT" data-body='{"featured":true}'>Feature</button>
      {{/ifeq}}
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/timeline-entries/{{id}}" data-confirm="Delete this timeline entry?">Delete</button>
    </div>
  </div>
  {{else}}
  <p style="padding:8px 0;opacity:0.7;">No timeline entries yet.</p>
  {{/each}}
</div>
''',

  'server_log_viewer': '''
<div style="display:flex;flex-direction:column;height:100%;">
  <div style="display:flex;gap:8px;align-items:center;margin-bottom:6px;">
    <span style="font-size:0.8rem;">Level:</span>
    <select name="level" data-set="level" data-refresh style="font-size:0.8rem;padding:2px 4px;">
      <option value="">All levels</option>
      <option value="ERROR">Error</option>
      <option value="WARNING">Warning</option>
      <option value="INFO">Info</option>
      <option value="DEBUG">Debug</option>
    </select>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-refresh style="margin-left:auto;">↻</button>
    <span style="font-size:0.75rem;opacity:0.6;">{{logs.total}} entries</span>
  </div>
  <div style="flex:1;overflow-y:auto;font-family:monospace;font-size:0.78rem;line-height:1.4;white-space:pre-wrap;color:inherit;">
    {{#each logs.logs}}
    <div>{{line}}</div>
    {{else}}
    <div style="opacity:0.6;font-family:sans-serif;">No log entries.</div>
    {{/each}}
  </div>
</div>
''',

  'website_traffic_analytics': '''
<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
    <span class="tendrilmesh-widget-title">🌐 Traffic Analytics</span>
    <select name="days" data-set="days" data-refresh style="font-size:0.8rem;padding:2px 4px;">
      <option value="7">Last 7 days</option>
      <option value="30">Last 30 days</option>
      <option value="90">Last 90 days</option>
    </select>
  </div>

  <div data-tab="overview" class="tendrilmesh-btn tendrilmesh-btn-sm tab-button active" style="align-self:flex-start;margin-bottom:6px;">Overview</div>
  <div data-tab="pages" class="tendrilmesh-btn tendrilmesh-btn-sm tab-button" style="align-self:flex-start;margin-bottom:6px;">Top Pages</div>
  <div data-tab="referrers" class="tendrilmesh-btn tendrilmesh-btn-sm tab-button" style="align-self:flex-start;margin-bottom:6px;">Referrers</div>

  <div data-tab-pane="overview" style="flex:1;overflow-y:auto;">
    <div style="display:flex;gap:16px;margin-bottom:16px;flex-wrap:wrap;">
      <div style="flex:1;min-width:120px;padding:12px;border:1px solid rgba(74,246,38,0.3);border-radius:4px;">
        <div style="font-size:1.5rem;font-weight:bold;">{{summary.pageviews}}</div>
        <div style="font-size:0.8rem;opacity:0.7;">Pageviews</div>
      </div>
      <div style="flex:1;min-width:120px;padding:12px;border:1px solid rgba(74,246,38,0.3);border-radius:4px;">
        <div style="font-size:1.5rem;font-weight:bold;">{{summary.unique_sessions}}</div>
        <div style="font-size:0.8rem;opacity:0.7;">Unique sessions</div>
      </div>
    </div>
    {{#if summary.top_pages}}
    <table class="data-table" style="width:100%;font-size:0.85rem;">
      <thead><tr><th style="text-align:left;padding:4px 8px;">Page</th><th style="text-align:left;padding:4px 8px;">Views</th></tr></thead>
      <tbody>
      {{#each summary.top_pages}}
      <tr><td style="padding:4px 8px;">{{page_slug}}</td><td style="padding:4px 8px;">{{views}}</td></tr>
      {{/each}}
      </tbody>
    </table>
    {{else}}
    <p style="opacity:0.7;">No pageviews recorded in this window yet.</p>
    {{/if}}
  </div>

  <div data-tab-pane="pages" style="flex:1;overflow-y:auto;display:none;">
    {{#if pages.pages}}
    <table class="data-table" style="width:100%;font-size:0.85rem;">
      <thead><tr><th style="text-align:left;padding:4px 8px;">Page</th><th style="text-align:left;padding:4px 8px;">Views</th></tr></thead>
      <tbody>
      {{#each pages.pages}}
      <tr><td style="padding:4px 8px;">{{page_slug}}</td><td style="padding:4px 8px;">{{views}}</td></tr>
      {{/each}}
      </tbody>
    </table>
    {{else}}
    <p style="opacity:0.7;">No page data in this window.</p>
    {{/if}}
  </div>

  <div data-tab-pane="referrers" style="flex:1;overflow-y:auto;display:none;">
    {{#if referrers.referrers}}
    <table class="data-table" style="width:100%;font-size:0.85rem;">
      <thead><tr><th style="text-align:left;padding:4px 8px;">Referrer</th><th style="text-align:left;padding:4px 8px;">Count</th></tr></thead>
      <tbody>
      {{#each referrers.referrers}}
      <tr><td style="padding:4px 8px;">{{#if referrer}}{{referrer}}{{else}}(direct){{/if}}</td><td style="padding:4px 8px;">{{count}}</td></tr>
      {{/each}}
      </tbody>
    </table>
    {{else}}
    <p style="opacity:0.7;">No referrer data in this window.</p>
    {{/if}}
  </div>
</div>
''',

  'page_sections': '''
<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">
    <span class="tendrilmesh-widget-title">/{{page}} sections</span>
    <div style="display:flex;gap:6px;">
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-refresh>↻</button>
    </div>
  </div>

  <details style="margin-bottom:8px;">
    <summary style="cursor:pointer;font-size:0.8rem;opacity:0.8;">+ Section</summary>
    <form data-form style="margin-top:8px;">
      <input name="id" type="text" placeholder="section-id (slug)" style="width:100%;margin-bottom:6px;padding:5px 8px;font-size:0.8rem;box-sizing:border-box;">
      <div class="opa-rich-editor" data-rich-editor style="margin-bottom:6px;">
        <div class="opa-rich-toolbar">
          <button type="button" data-cmd="bold" title="Bold"><b>B</b></button>
          <button type="button" data-cmd="italic" title="Italic"><i>I</i></button>
          <button type="button" data-cmd="underline" title="Underline"><u>U</u></button>
          <button type="button" data-cmd="formatBlock" data-value="h2" title="Heading">H2</button>
          <button type="button" data-cmd="insertUnorderedList" title="List">•≡</button>
          <button type="button" data-cmd="formatBlock" data-value="blockquote" title="Quote">❝</button>
          <button type="button" data-cmd="createLink" title="Link">🔗</button>
        </div>
        <div class="opa-rich-body" contenteditable="true" style="min-height:140px"></div>
        <input type="hidden" name="html" value="">
      </div>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/pages/{{page}}/sections">Add</button>
    </form>
  </details>

  {{#each sections}}
  <div style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">
    <div style="display:flex;align-items:center;gap:8px;margin-bottom:4px;">
      <span style="font-weight:600;font-size:0.8rem;opacity:0.8;">{{id}}</span>
      <span style="flex:1;"></span>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/pages/{{page}}/sections/{{id}}" data-confirm="Delete section '{{id}}'?">Delete</button>
    </div>
    <div style="font-size:0.78rem;opacity:0.6;margin-bottom:4px;">{{preview}}</div>
    <details>
      <summary style="cursor:pointer;font-size:0.78rem;opacity:0.7;">Edit</summary>
      <form data-form style="margin-top:6px;">
        <div class="opa-rich-editor" data-rich-editor style="margin-bottom:6px;">
          <div class="opa-rich-toolbar">
            <button type="button" data-cmd="bold" title="Bold"><b>B</b></button>
            <button type="button" data-cmd="italic" title="Italic"><i>I</i></button>
            <button type="button" data-cmd="underline" title="Underline"><u>U</u></button>
            <button type="button" data-cmd="formatBlock" data-value="h2" title="Heading">H2</button>
            <button type="button" data-cmd="insertUnorderedList" title="List">•≡</button>
            <button type="button" data-cmd="formatBlock" data-value="blockquote" title="Quote">❝</button>
            <button type="button" data-cmd="createLink" title="Link">🔗</button>
          </div>
          <div class="opa-rich-body" contenteditable="true" style="min-height:180px">{{{content.html}}}</div>
          <input type="hidden" name="html" value="">
        </div>
        <div style="display:flex;gap:6px;margin-top:6px;">
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-method="PUT" data-post="/admin/pages/{{page}}/sections/{{id}}">Save</button>
        </div>
      </form>
    </details>
  </div>
  {{else}}
  <p style="padding:12px 0;opacity:0.7;font-size:0.85rem;">No editable sections on this page.</p>
  {{/each}}
</div>
''',

  'reputation_trust': '''
<div data-detail-scope style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  <div class="tendrilmesh-widget-header"><span>🤝 REPUTATION &amp; TRUST</span></div>
  <div style="display:flex;gap:4px;padding:8px 16px 0;">
    <button type="button" class="tab-button active" data-tab="rep">My Reputation</button>
    <button type="button" class="tab-button" data-tab="rels">Trust Relationships</button>
    <button type="button" class="tab-button" data-tab="mesh">Mesh Trust</button>
    <button type="button" class="tab-button" data-tab="establish">Establish Trust</button>
  </div>
  <div style="flex:1;overflow-y:auto;padding:16px;">

    <div data-tab-pane="rep">
      <div style="display:flex;gap:16px;margin-bottom:16px;flex-wrap:wrap;">
        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">
          <div style="font-size:1.6rem;font-weight:bold;">{{rep.reputation_score}}</div>
          <div class="content-item-meta">Reputation</div>
        </div>
        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">
          <div style="font-size:1.6rem;font-weight:bold;">{{rep.access_level}}</div>
          <div class="content-item-meta">Access Tier</div>
        </div>
        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">
          <div style="font-size:1.6rem;font-weight:bold;">{{#ifeq rep.can_access_p2p true}}Yes{{else}}No{{/ifeq}}</div>
          <div class="content-item-meta">P2P Access</div>
        </div>
        <div class="content-item" style="flex:1;min-width:100px;text-align:center;">
          <div style="font-size:1.6rem;font-weight:bold;">{{rep.activity_status}}</div>
          <div class="content-item-meta">Activity</div>
        </div>
      </div>

      <table class="data-table" style="margin-bottom:12px;">
        {{#each rep.stats_rows}}<tr><td>{{label}}</td><td>{{value}}</td></tr>{{/each}}
      </table>

      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-detail="/reputation/token">Generate reputation token</button>
      <div data-detail-out style="margin-top:10px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;display:none;"></div>

      <h4 style="margin-top:20px;">Recent history</h4>
      <table class="data-table">
        <tr><th>When</th><th>Change</th><th>Reason</th><th>New score</th></tr>
        {{#each hist.data}}
        <tr><td>{{created_at}}</td><td>{{score_change}}</td><td>{{reason}}</td><td>{{new_score}}</td></tr>
        {{else}}
        <tr><td colspan="4" class="content-item-meta">No history yet.</td></tr>
        {{/each}}
      </table>
    </div>

    <div data-tab-pane="rels" style="display:none;">
      <table class="data-table">
        <tr><th>Peer</th><th>Trust level</th><th>Established</th><th></th></tr>
        {{#each rels.data}}
        <tr>
          <td>{{peer_name}}</td>
          <td>{{trust_label}}</td>
          <td>{{established_at}}</td>
          <td><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/trust/{{id}}" data-confirm="Revoke this trust relationship?">Revoke</button></td>
        </tr>
        {{else}}
        <tr><td colspan="4" class="content-item-meta">No trust relationships yet.</td></tr>
        {{/each}}
      </table>
    </div>

    <div data-tab-pane="mesh" style="display:none;">
      <p class="content-item-meta">{{nodes.trusted_count}} of {{nodes.total}} peer(s) trusted. Trust is automatic once a peer's reputation estimation exceeds 5.0; the control plane is trusted by default.</p>
      <table class="data-table">
        <tr><th>Peer</th><th>Address</th><th>Estimation</th><th>Trust</th><th>Source</th><th>Trusted peers</th><th>Status</th><th></th></tr>
        {{#each nodes.nodes}}
        <tr>
          <td>{{display_name}}</td>
          <td>{{address_label}}</td>
          <td>{{reputation_score}}</td>
          <td>{{#if display_trust_label}}{{display_trust_label}}{{else}}—{{/if}}</td>
          <td>{{source_label}}</td>
          <td>{{trusted_peers_count}}</td>
          <td>{{status}}</td>
          <td>
            {{#if can_toggle}}
              {{#ifeq trusted true}}
              <button type="button" class="tab-button" data-method="PUT" data-body='{"trusted":false}' data-post="{{toggle_url}}">Revoke</button>
              {{else}}
              <button type="button" class="tab-button" data-method="PUT" data-body='{"trusted":true}' data-post="{{toggle_url}}">Trust</button>
              {{/ifeq}}
            {{/if}}
          </td>
        </tr>
        {{/each}}
      </table>
    </div>

    <div data-tab-pane="establish" style="display:none;">
      <p class="content-item-meta">Enter a peer's user ID and the reputation token they shared with you. Both parties must have a reputation of at least 10.0.</p>
      <form data-form style="max-width:520px;display:flex;flex-direction:column;gap:10px;">
        <label style="font-size:0.8rem;">Peer user ID<input name="peer_id" type="number" class="form-input" placeholder="Peer user ID" style="width:100%;"></label>
        <label style="font-size:0.8rem;">Peer reputation token<textarea name="peer_reputation_token" class="form-input" rows="3" placeholder="Peer reputation token" style="width:100%;"></textarea></label>
        <div><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/trust/establish">Establish trust</button></div>
      </form>
    </div>

  </div>
</div>
''',

  'messages': '''
<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  <div style="display:flex;gap:4px;padding:8px 16px 0;flex-wrap:wrap;">
    <button type="button" class="tab-button active" data-tab="messages">Messages</button>
    <button type="button" class="tab-button" data-tab="comments">Comments</button>
    <button type="button" class="tab-button" data-tab="subs">Subscribers</button>
    <button type="button" class="tab-button" data-tab="fans">Fans</button>
    <button type="button" class="tab-button" data-tab="groups">Fan groups</button>
  </div>
  <div style="flex:1;overflow-y:auto;padding:16px;">

    <div data-tab-pane="messages">
      <select data-set="mstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">
        <option value="new">New</option>
        <option value="read">Read</option>
        <option value="archived">Archived</option>
        <option value="">All</option>
      </select>
      <p class="messages-count">{{msg.total}} message(s)</p>
      {{#each msg.data}}
      <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">
        <div style="display:flex;justify-content:space-between;gap:8px;">
          <strong>{{name}} &lt;{{email}}&gt;</strong>
          <span>{{subject}}</span>
        </div>
        <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>
        <div style="display:flex;gap:6px;flex-wrap:wrap;">
          {{#ifeq status new}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"read"}' data-post="/admin/messages/{{id}}/status">Mark read</button>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"archived"}' data-post="/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}
          {{#ifeq status read}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"new"}' data-post="/admin/messages/{{id}}/status">Mark new</button>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"archived"}' data-post="/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}
          {{#ifeq status archived}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"new"}' data-post="/admin/messages/{{id}}/status">Mark new</button>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"read"}' data-post="/admin/messages/{{id}}/status">Mark read</button>{{/ifeq}}
        </div>
      </div>
      {{else}}
      <p class="messages-empty">No messages.</p>
      {{/each}}
    </div>

    <div data-tab-pane="comments" style="display:none;">
      <select data-set="cstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;">
        <option value="pending">Pending</option>
        <option value="approved">Approved</option>
        <option value="rejected">Rejected</option>
        <option value="spam">Spam</option>
        <option value="">All</option>
      </select>
      <p class="messages-count">{{com.total}} comment(s)</p>
      {{#each com.data}}
      <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">
        <div style="display:flex;justify-content:space-between;gap:8px;">
          <strong>{{author_name}} on {{collection}}/{{slug}}</strong>
          <span class="comment-date">{{date_label}}</span>
        </div>
        <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>
        <div style="display:flex;gap:6px;flex-wrap:wrap;">
          {{#ifeq status approved}}{{else}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"approved"}' data-post="/admin/comments/{{id}}/status">Approve</button>{{/ifeq}}
          {{#ifeq status rejected}}{{else}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"rejected"}' data-post="/admin/comments/{{id}}/status">Reject</button>{{/ifeq}}
          {{#ifeq status spam}}{{else}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"spam"}' data-post="/admin/comments/{{id}}/status">Spam</button>{{/ifeq}}
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/comments/{{id}}" data-confirm="Delete this comment?">Delete</button>
        </div>
      </div>
      {{else}}
      <p class="messages-empty">No comments.</p>
      {{/each}}
    </div>

    <div data-tab-pane="subs" style="display:none;">
      <p class="messages-count">{{subs.subscribers.length}} subscriber(s)</p>
      {{#each subs.subscribers}}
      <div style="padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.2);">
        <strong>{{email}}</strong>
        <span> {{name}} · {{date_label}}</span>
      </div>
      {{else}}
      <p class="messages-empty">No subscribers yet.</p>
      {{/each}}
    </div>

    <div data-tab-pane="fans" style="display:none;">
      <div style="display:flex;gap:6px;padding:4px 0 8px;">
        <input data-set="fq" data-refresh placeholder="Search fans…" value="" style="flex:1;padding:5px 8px;font-size:0.8rem;">
      </div>
      <p class="messages-count">{{fans.data.length}} fan(s)</p>
      {{#each fans.data}}
      <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">
        <div style="display:flex;justify-content:space-between;gap:8px;">
          <strong>{{name}} &lt;{{email}}&gt;</strong>
          <span class="messages-count">{{#ifeq is_subscribed 1}}subscribed{{else}}unsubscribed{{/ifeq}}</span>
        </div>
        <p style="margin:6px 0;">{{city}} · joined {{joined_label}}</p>
        <div style="display:flex;gap:6px;">
          {{#ifeq is_subscribed 1}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"is_subscribed":false}' data-post="/admin/fans/{{id}}">Unsubscribe</button>{{else}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"is_subscribed":true}' data-post="/admin/fans/{{id}}">Subscribe</button>{{/ifeq}}
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/fans/{{id}}" data-confirm="Delete this fan?">Delete</button>
        </div>
      </div>
      {{else}}
      <p class="messages-empty">No fans found.</p>
      {{/each}}
    </div>

    <div data-tab-pane="groups" style="display:none;">
      <form data-form style="display:flex;gap:6px;padding:4px 0 8px;flex-wrap:wrap;">
        <input name="name" placeholder="Group name" required style="flex:2;padding:5px 8px;font-size:0.8rem;">
        <input name="description" placeholder="Description (optional)" style="flex:3;padding:5px 8px;font-size:0.8rem;">
        <input name="status" type="hidden" value="active">
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/fan-groups">Create</button>
      </form>
      {{#each groups.data}}
      <div style="padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.2);">
        <div style="display:flex;justify-content:space-between;">
          <strong>{{name}}</strong>
          <span class="messages-count">{{member_count}} members</span>
        </div>
        <div class="messages-row-meta">{{slug}} · {{status}} · {{description}}</div>
        <div style="display:flex;gap:6px;margin-top:6px;">
          {{#ifeq status active}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"archived"}' data-post="/admin/fan-groups/{{id}}">Archive</button>{{else}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"active"}' data-post="/admin/fan-groups/{{id}}">Activate</button>{{/ifeq}}
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/fan-groups/{{id}}" data-confirm="Delete this fan group?">Delete</button>
        </div>
      </div>
      {{else}}
      <p class="messages-empty">No fan groups yet.</p>
      {{/each}}
    </div>

  </div>
</div>
''',

  'digital_commons': '''
<div style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  <div style="display:flex;gap:4px;padding:8px 16px 0;flex-wrap:wrap;">
    <button type="button" class="tab-button active" data-tab="browse">Browse</button>
    <button type="button" class="tab-button" data-tab="search">Search</button>
    <button type="button" class="tab-button" data-tab="trending">Trending</button>
    <button type="button" class="tab-button" data-tab="upload">Upload</button>
    <button type="button" class="tab-button" data-tab="groups">Groups</button>
  </div>
  <div style="flex:1;overflow-y:auto;padding:16px;">

    <div data-tab-pane="browse">
      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;">
        {{#each browse.data}}
        <div class="content-item">
          <div class="content-item-title">{{name}}</div>
          <div class="content-item-meta">{{type}} · ★ {{rating}} · {{download_count}} downloads</div>
          {{#if license}}<div class="content-item-meta">License: {{license}}</div>{{/if}}
          <div class="content-item-meta">{{size_label}} · {{tags_label}} · {{created_label}}</div>
          <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap;">
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-download="/digital-commons/resources/{{id}}/download" data-download-as="{{name}}">⬇</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-prompt="Rate 1–5:" data-prompt-field="rating" data-post="/digital-commons/resources/{{id}}/rate">★</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/digital-commons/resources/{{id}}/share">📡</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/digital-commons/resources/{{id}}" data-confirm="Delete &quot;{{name}}&quot;?">🗑️</button>
          </div>
        </div>
        {{else}}
        <p class="content-item-meta">No resources yet.</p>
        {{/each}}
      </div>
    </div>

    <div data-tab-pane="search" style="display:none;">
      <div style="display:flex;gap:8px;margin-bottom:12px;flex-wrap:wrap;">
        <input data-set="sq" data-refresh placeholder="Search…" style="flex:1;min-width:140px;padding:6px 8px;font-size:0.85rem;">
        <input data-set="stype" data-refresh placeholder="type (image, document…)" style="width:160px;padding:6px 8px;font-size:0.85rem;">
        <input data-set="stags" data-refresh placeholder="tags (comma-sep)" style="width:160px;padding:6px 8px;font-size:0.85rem;">
      </div>
      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;">
        {{#each search.results}}
        <div class="content-item">
          <div class="content-item-title">{{name}}</div>
          <div class="content-item-meta">{{type}} · ★ {{rating}} · {{download_count}} downloads</div>
          {{#if license}}<div class="content-item-meta">License: {{license}}</div>{{/if}}
          <div class="content-item-meta">{{size_label}} · {{tags_label}} · {{created_label}}</div>
          <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap;">
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-download="/digital-commons/resources/{{id}}/download" data-download-as="{{name}}">⬇</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-prompt="Rate 1–5:" data-prompt-field="rating" data-post="/digital-commons/resources/{{id}}/rate">★</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/digital-commons/resources/{{id}}/share">📡</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/digital-commons/resources/{{id}}" data-confirm="Delete &quot;{{name}}&quot;?">🗑️</button>
          </div>
        </div>
        {{else}}
        <p class="content-item-meta">No results.</p>
        {{/each}}
      </div>
    </div>

    <div data-tab-pane="trending" style="display:none;">
      <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;">
        {{#each trending.trending}}
        <div class="content-item">
          <div class="content-item-title">{{name}}</div>
          <div class="content-item-meta">{{type}} · ★ {{rating}} · {{download_count}} downloads</div>
          {{#if license}}<div class="content-item-meta">License: {{license}}</div>{{/if}}
          <div class="content-item-meta">{{size_label}} · {{tags_label}} · {{created_label}}</div>
          <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap;">
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-download="/digital-commons/resources/{{id}}/download" data-download-as="{{name}}">⬇</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-prompt="Rate 1–5:" data-prompt-field="rating" data-post="/digital-commons/resources/{{id}}/rate">★</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/digital-commons/resources/{{id}}/share">📡</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/digital-commons/resources/{{id}}" data-confirm="Delete &quot;{{name}}&quot;?">🗑️</button>
          </div>
        </div>
        {{else}}
        <p class="content-item-meta">Nothing trending in the last 7 days.</p>
        {{/each}}
      </div>
    </div>

    <div data-tab-pane="upload" style="display:none;">
      <form data-form style="max-width:520px;display:flex;flex-direction:column;gap:10px;">
        <label style="font-size:0.8rem;">Name<input name="name" class="form-input" placeholder="Resource name" required style="width:100%;"></label>
        <label style="font-size:0.8rem;">Type<select name="type" class="form-select" style="width:100%;">
          <option value="document">document</option><option value="image">image</option><option value="video">video</option>
          <option value="audio">audio</option><option value="dataset">dataset</option><option value="code">code</option><option value="other">other</option>
        </select></label>
        <label style="font-size:0.8rem;">Description<textarea name="description" class="form-input" rows="3" style="width:100%;"></textarea></label>
        <label style="font-size:0.8rem;">License<input name="license" class="form-input" placeholder="MIT, CC-BY…" style="width:100%;"></label>
        <label style="font-size:0.8rem;">Tags<input name="tags" class="form-input" placeholder="comma-separated" style="width:100%;"></label>
        <label style="font-size:0.8rem;">Group<select name="group" class="form-select" style="width:100%;">
          <option value="">— none —</option>
          {{#each groups.groups}}<option value="{{slug}}">{{name}}</option>{{/each}}
        </select></label>
        <label style="font-size:0.8rem;">Visibility<select name="permission_level" class="form-select" style="width:100%;">
          <option value="public">public</option><option value="private">private</option><option value="collaborative">collaborative</option>
        </select></label>
        <label style="font-size:0.8rem;">File<input name="file" type="file" class="form-input" style="width:100%;"></label>
        <div><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-upload="/digital-commons/resources">Create resource + upload</button></div>
      </form>
    </div>

    <div data-tab-pane="groups" style="display:none;">
      <form data-form data-collect data-post="/digital-commons/groups" style="display:flex;gap:6px;margin-bottom:14px;flex-wrap:wrap;">
        <input name="name" placeholder="New group name *" required style="flex:2;min-width:160px;padding:6px 8px;font-size:0.85rem;">
        <input name="description" placeholder="Description (optional)" style="flex:3;min-width:200px;padding:6px 8px;font-size:0.85rem;">
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm">Create group</button>
      </form>
      {{#each groups.groups}}
      <div class="content-item" style="margin-bottom:10px;">
        <div class="content-item-title">👥 {{name}}</div>
        <div class="content-item-meta">{{member_count}} member{{#if member_count}}s{{/if}} · {{resource_count}} resource{{#if resource_count}}s{{/if}}{{#if description}} · {{description}}{{/if}}</div>
        <div style="display:flex;gap:8px;margin-top:6px;align-items:center;">
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/digital-commons/groups/{{slug}}/join" data-method="POST" data-refresh>Join</button>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/digital-commons/groups/{{slug}}/leave" data-method="POST" data-refresh>Leave</button>
        </div>
      </div>
      {{else}}
      <p class="content-item-meta">No commons groups yet.</p>
      {{/each}}
    </div>

  </div>
</div>
''',

  'remote_admin': '''
<div style="font-size:0.85rem;">
  <h4 class="village-subhead">Node admin — {{nodes.nodes.length}} node(s)</h4>
  {{#each nodes.nodes}}
  <div class="village-card" style="margin-bottom:12px;">
    <div style="display:flex;justify-content:space-between;align-items:center;">
      <span>{{display_name}} — {{address}}</span>
      <span class="village-chip">{{status}}</span>
    </div>

    <h5 class="village-subhead" style="margin-top:10px;">Traffic (24h)</h5>
    <div class="village-stats">
      <span class="village-chip">requests: {{traffic.requests}}</span>
      <span class="village-chip">visitors: {{traffic.visitors}}</span>
      <span class="village-chip">bandwidth: {{traffic.bandwidth}}</span>
      <span class="village-chip">errors: {{traffic.errors}}</span>
    </div>
    {{#each traffic.pages}}
    <div class="village-hint" style="margin-top:4px;">• {{label}} — {{count}}</div>
    {{/each}}

    <h5 class="village-subhead" style="margin-top:10px;">Node users</h5>
    {{#if users_available}}
      {{#each users}}
      <div style="display:flex;gap:8px;align-items:center;padding:2px 0;">
        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>
        <select class="form-select" style="width:auto;" data-method="PUT" data-change-field="role" data-change-post="{{proxy}}users/{{id}}/role">
          {{#each role_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{value}}</option>{{/each}}
        </select>
      </div>
      {{else}}
      <p class="village-hint">No users.</p>
      {{/each}}
      {{#if users_overflow}}<p class="village-hint">…and {{users_overflow}} more</p>{{/if}}
    {{else}}
      <p class="village-hint">User admin unavailable on this node.</p>
    {{/if}}

    {{#if village}}
    <h5 class="village-subhead" style="margin-top:10px;">Village</h5>
    <div class="village-stats">
      <span class="village-chip">village: {{village.name}}</span>
      <span class="village-chip">hosted: {{#if village.hosted}}yes{{else}}no{{/if}}</span>
      <span class="village-chip">members: {{village.member_count}}</span>
      {{#if village.geo_label}}<span class="village-chip">geo: {{village.geo_label}}</span>{{/if}}
    </div>
    <div style="margin-top:6px;">
      {{#each village.vitals}}
      <div style="display:flex;align-items:center;gap:6px;">
        <span style="width:52px;" class="village-hint">{{key}}</span>
        <div style="flex:1;background:#3a3f44;border-radius:3px;height:8px;overflow:hidden;">
          <div style="height:8px;border-radius:3px;width:{{pct}}%;background:{{color}};"></div>
        </div>
      </div>
      {{/each}}
    </div>

    {{#if village.members}}
    <h5 class="village-subhead" style="margin-top:10px;">Village members ({{village.members.length}})</h5>
    {{#each village.members}}
    <div style="display:flex;gap:8px;align-items:center;padding:2px 0;">
      <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>
      <select class="form-select" style="width:auto;" data-method="POST" data-change-field="role" data-change-post="{{proxy}}village/role/{{user_id}}">
        {{#each role_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{value}}</option>{{/each}}
      </select>
    </div>
    {{/each}}
    {{/if}}

    {{#if village.petitions}}
    <h5 class="village-subhead" style="margin-top:10px;">Pending petitions ({{village.petitions.length}})</h5>
    {{#each village.petitions}}
    <div style="display:flex;gap:6px;align-items:center;padding:2px 0;">
      <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>
      <button type="button" class="village-btn" data-post="{{proxy}}village/petitions/{{id}}/approve">✓</button>
      <button type="button" class="village-btn" data-post="{{proxy}}village/petitions/{{id}}/deny">✗</button>
    </div>
    {{/each}}
    {{/if}}

    <div style="margin-top:8px;display:flex;gap:6px;flex-wrap:wrap;">
      {{#ifeq village.hosted true}}{{else}}<button type="button" class="village-btn" data-post="{{proxy}}village/host" data-body='{"hosted":true}'>Host village</button>{{/ifeq}}
      {{#ifeq village.hosted true}}<button type="button" class="village-btn" data-post="{{proxy}}village/host" data-body='{"hosted":false}'>Unhost village</button>{{/ifeq}}
      <button type="button" class="village-btn" data-prompt="Invite village member by email:" data-prompt-field="email" data-post="{{proxy}}village/invite">Invite</button>
      <button type="button" class="village-btn" data-confirm="Reset the village geomap?" data-post="{{proxy}}village/reset" data-body='{"confirm":"reset-geomap"}'>Reset geomap</button>
      <button type="button" class="village-btn" data-confirm="Reseed the village world?" data-post="{{proxy}}village/reseed" data-body='{"confirm":"reseed-world"}'>Reseed world</button>
    </div>
    {{/if}}
  </div>
  {{else}}
  <p class="village-hint">No nodes have enabled remote administration.</p>
  {{/each}}
</div>
''',
  'diagnostics': '''
<div style="display:flex;gap:12px;margin-bottom:12px;flex-wrap:wrap;">
  <div class="content-item" style="flex:1;min-width:90px;text-align:center;">
    <div style="font-size:1.4rem;font-weight:bold;">{{diag.summary.pass}}</div>
    <div class="content-item-meta">Pass</div>
  </div>
  <div class="content-item" style="flex:1;min-width:90px;text-align:center;">
    <div style="font-size:1.4rem;font-weight:bold;">{{diag.summary.warn}}</div>
    <div class="content-item-meta">Warn</div>
  </div>
  <div class="content-item" style="flex:1;min-width:90px;text-align:center;">
    <div style="font-size:1.4rem;font-weight:bold;">{{diag.summary.fail}}</div>
    <div class="content-item-meta">Fail</div>
  </div>
</div>
{{#if diag.ran_at}}
<div class="content-item-meta" style="margin-bottom:8px;">Ran {{diag.ran_at}}{{#if diag.node}} · {{diag.node}}{{/if}}</div>
{{/if}}

<div class="diagnostics-section-label" style="margin:12px 0 6px;">SERVER CHECKS</div>
{{#each diag.checks}}
<div class="diagnostics-check diagnostics-{{status}}">
  <span class="diagnostics-name">{{name}}</span>
  <span class="diagnostics-detail">{{detail}}</span>
</div>
{{else}}
<div class="content-item-meta">No check results — admin role required or checks unavailable.</div>
{{/each}}

<div class="diagnostics-section-label" style="margin:16px 0 6px;">WIDGET CHANNELS</div>
<div data-probe-url="/profile" data-probe-label="Profile">…</div>
<div data-probe-url="/page-config" data-probe-label="Page config">…</div>
<div data-probe-url="/rendering-config" data-probe-label="Rendering config">…</div>
<div data-probe-url="/stats" data-probe-label="Site stats">…</div>
<div data-probe-url="/users" data-probe-label="User management">…</div>
<div data-probe-url="/assets/user" data-probe-label="Media library">…</div>
<div data-probe-url="/content/blog" data-probe-label="Blog">…</div>
<div data-probe-url="/content/projects" data-probe-label="Projects">…</div>
<div data-probe-url="/content/events" data-probe-label="Events">…</div>
<div data-probe-url="/content/gallery" data-probe-label="Media gallery">…</div>
<div data-probe-url="/content/merch" data-probe-label="Merch">…</div>
<div data-probe-url="/content/statuses" data-probe-label="Statuses">…</div>
<div data-probe-url="/content/songs" data-probe-label="Music library">…</div>
<div data-probe-url="/content/venues" data-probe-label="Venues">…</div>
<div data-probe-url="/content/timeline" data-probe-label="Timeline">…</div>
<div data-probe-url="/admin/series" data-probe-label="Series">…</div>
<div data-probe-url="/admin/comments" data-probe-label="Comments">…</div>
<div data-probe-url="/admin/messages" data-probe-label="Messages">…</div>
<div data-probe-url="/admin/fans" data-probe-label="Fans">…</div>
<div data-probe-url="/admin/fan-groups" data-probe-label="Fan groups">…</div>
<div data-probe-url="/admin/newsletter-subscribers" data-probe-label="Newsletter">…</div>
<div data-probe-url="/admin/merch-sales" data-probe-label="Merch sales">…</div>
<div data-probe-url="/admin/donations" data-probe-label="Donations">…</div>
<div data-probe-url="/admin/payment-settings" data-probe-label="Payment settings">…</div>
<div data-probe-url="/admin/website-requests" data-probe-label="Website requests">…</div>
<div data-probe-url="/admin/site-config" data-probe-label="Site config">…</div>
<div data-probe-url="/admin/analytics/summary" data-probe-label="Analytics">…</div>
<div data-probe-url="/dashboard/logs" data-probe-label="Log viewer">…</div>
<div data-probe-url="/support/tickets" data-probe-label="Support tickets">…</div>
<div data-probe-url="/admin/nodes" data-probe-label="Node monitor">…</div>
<div data-probe-url="/admin/nodes/metrics/summary" data-probe-label="Node metrics">…</div>
<div data-probe-url="/reputation/token" data-probe-label="Reputation">…</div>
<div data-probe-url="/digital-commons/resources" data-probe-label="Digital commons">…</div>
<div data-probe-url="/admin/diagnostics" data-probe-label="Diagnostics">…</div>
''',

  'workflow_board': '''
<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">
  <button type="button" class="tab-button active" data-tab="board">Board</button>
  <button type="button" class="tab-button" data-tab="start">Start Instance</button>
</div>

<div data-tab-pane="board">
  {{#each board}}
  <div class="content-item" style="margin-bottom:10px;">
    <div class="content-item-title">{{name}} <span class="content-item-meta">({{key}})</span></div>
    <div style="display:flex;flex-wrap:wrap;gap:4px;margin:6px 0 8px;">
      {{#each stages}}
      <span class="wf-stage{{#ifeq terminal true}} wf-stage-terminal{{/ifeq}}" style="font-size:0.72rem;padding:2px 8px;border-radius:10px;border:1px solid rgba(128,128,128,0.35);opacity:{{#ifeq terminal true}}0.75{{else}}1{{/ifeq}};">{{label}}</span>
      {{/each}}
    </div>
    {{#each instances}}
    <div style="border-left:3px solid rgba(90,140,90,0.6);padding:4px 8px;margin:4px 0;background:rgba(255,255,255,0.03);">
      <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
        <strong>#{{id}}</strong>
        <span class="content-item-meta">{{subject_type}}{{#if subject_id}} · {{subject_id}}{{/if}}</span>
        <span class="wf-stage" style="font-size:0.72rem;padding:2px 8px;border-radius:10px;border:1px solid rgba(90,140,220,0.5);">{{stage_label}}</span>
        <span class="content-item-meta">{{updated_at}}</span>
      </div>
      <div style="display:flex;gap:4px;margin-top:4px;flex-wrap:wrap;">
        {{#each allowed_targets}}
        <button type="button" class="tab-button" style="font-size:0.72rem;"
          data-post="/workflows/instances/{{id}}/transition"
          data-body='{"to":"{{to}}"}'
          data-prompt="Note (optional)"
          data-prompt-field="note"
          data-confirm="Move to {{label}}?">→ {{label}}</button>
        {{else}}
        <span class="content-item-meta" style="font-size:0.72rem;">no actions available to you</span>
        {{/each}}
        <button type="button" class="tab-button" style="font-size:0.72rem;opacity:0.7;"
          data-detail="/workflows/instances/{{id}}"
          data-detail-out="wf-detail-{{id}}">history</button>
      </div>
      <div data-detail-scope data-detail-out="wf-detail-{{id}}" style="margin-top:4px;"></div>
    </div>
    {{else}}
    <div class="content-item-meta" style="font-size:0.8rem;">No active instances.</div>
    {{/each}}
  </div>
  {{else}}
  <div class="content-item-meta">No workflow definitions yet.</div>
  {{/each}}
</div>

<div data-tab-pane="start" style="display:none;">
  <form data-form data-post="/workflows/instances" data-collect style="display:grid;gap:8px;max-width:520px;">
    <label>Pipeline
      <select name="workflow" required>
        {{#each board}}<option value="{{key}}">{{name}}</option>{{/each}}
      </select>
    </label>
    <label>Subject type <input name="subject_type" value="generic" /></label>
    <label>Subject ID <input name="subject_id" /></label>
    <button type="submit" class="tab-button">Start instance</button>
  </form>
</div>
''',

  'asset_schedule': '''
<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">
  <button type="button" class="tab-button active" data-tab="assets">Assets</button>
  <button type="button" class="tab-button" data-tab="book">Book</button>
  <button type="button" class="tab-button" data-tab="roster">Roster</button>
</div>

<div data-tab-pane="assets">
  <table class="data-table" style="width:100%;font-size:0.85rem;">
    <thead><tr style="text-align:left;opacity:0.7;">
      <th style="padding:4px 6px;">Asset</th><th style="padding:4px 6px;">Kind</th>
      <th style="padding:4px 6px;">Buffer</th><th style="padding:4px 6px;">Cap</th>
    </tr></thead>
    <tbody>
      {{#each assets}}
      <tr style="border-top:1px solid rgba(128,128,128,0.12);">
        <td style="padding:6px;">{{name}} <span class="content-item-meta">({{key}})</span></td>
        <td style="padding:6px;">{{kind}}</td>
        <td style="padding:6px;">{{buffer_min}}m</td>
        <td style="padding:6px;">{{capacity}}</td>
      </tr>
      {{else}}<tr><td colspan="4" style="padding:12px;opacity:0.7;">No assets defined.</td></tr>{{/each}}
    </tbody>
  </table>
  <h4 style="margin-top:14px;">Upcoming bookings</h4>
  {{#each bookings}}
  <div class="content-item" style="margin-bottom:4px;">
    <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
      <strong>#{{id}}</strong>
      <span>{{starts_at}} → {{ends_at}}</span>
      <span class="content-item-meta">{{holder_label}}{{#if note}} · {{note}}{{/if}}</span>
      <span class="wf-stage" style="font-size:0.72rem;padding:1px 8px;border-radius:10px;border:1px solid rgba(128,128,128,0.4);">{{status}}</span>
      {{#ifeq status confirmed}}
      <button type="button" class="tab-button" style="font-size:0.72rem;"
        data-method="DELETE" data-post="/schedule/bookings/{{id}}"
        data-confirm="Cancel booking #{{id}}?">cancel</button>
      {{/ifeq}}
    </div>
  </div>
  {{else}}<div class="content-item-meta">No bookings.</div>{{/each}}
</div>

<div data-tab-pane="book" style="display:none;">
  <form data-form data-post="/schedule/bookings" data-collect style="display:grid;gap:8px;max-width:480px;">
    <label>Asset
      <select name="asset" required>
        {{#each assets}}<option value="{{key}}">{{name}}</option>{{/each}}
      </select>
    </label>
    <label>Starts <input name="starts_at" type="datetime-local" required /></label>
    <label>Ends <input name="ends_at" type="datetime-local" required /></label>
    <label>Note <input name="note" /></label>
    <label>Reference type <input name="ref_type" placeholder="job / booking / shift…" /></label>
    <label>Reference ID <input name="ref_id" /></label>
    <button type="submit" class="tab-button">Book asset</button>
  </form>
  <div class="content-item-meta" style="margin-top:6px;">Times are interpreted in your local timezone.</div>
</div>

<div data-tab-pane="roster" style="display:none;">
  <form data-form data-post="/schedule/shifts" data-collect style="display:grid;gap:8px;max-width:480px;margin-bottom:14px;">
    <label>Role <input name="role" placeholder="clerk / driver / guide…" /></label>
    <label>Label <input name="label" placeholder="optional name" /></label>
    <label>Starts <input name="starts_at" type="datetime-local" required /></label>
    <label>Ends <input name="ends_at" type="datetime-local" required /></label>
    <label>Note <input name="note" /></label>
    <button type="submit" class="tab-button">Add shift</button>
  </form>
  {{#each shifts}}
  <div class="content-item" style="margin-bottom:4px;">
    <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
      <strong>#{{id}}</strong>
      <span>{{starts_at}} → {{ends_at}}</span>
      <span class="content-item-meta">{{#if role}}{{role}}{{/if}}{{#if label}} · {{label}}{{/if}}{{#if note}} · {{note}}{{/if}}</span>
      <button type="button" class="tab-button" style="font-size:0.72rem;"
        data-method="DELETE" data-post="/schedule/shifts/{{id}}"
        data-confirm="Delete shift #{{id}}?">delete</button>
    </div>
  </div>
  {{else}}<div class="content-item-meta">No shifts in range.</div>{{/each}}
</div>
''',
  'catalog_list': '''
<div class="catalog-list">
{{#each items}}
<div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.18);">
  <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;">
    <strong style="font-size:0.9rem;">{{name}}</strong>
    <span style="font-size:0.85rem;opacity:0.85;">{{price_cents}} &#162; {{currency}}</span>
  </div>
  <div style="font-size:0.75rem;opacity:0.65;margin:2px 0;">
    {{sku}}{{#if stock}} &middot; stock {{stock}}{{/if}}{{#if compare_at_cents}} &middot; was {{compare_at_cents}} &#162;{{/if}}{{#if active}} &middot; live{{else}} &middot; hidden{{/if}}
  </div>
  <div style="font-size:0.78rem;opacity:0.8;">{{description}}</div>
</div>
{{else}}<p style="opacity:0.7;font-size:0.85rem;">No catalog items yet.</p>{{/each}}

<h3 style="margin:22px 0 8px;font-size:0.85rem;">Add / update product</h3>
<form data-form style="display:grid;gap:8px;max-width:520px;">
  <label>SKU <input name="sku" required placeholder="OP1-FIELD" /></label>
  <label>Name <input name="name" required /></label>
  <label>Description <input name="description" /></label>
  <div style="display:flex;gap:8px;">
    <label style="flex:1;">Price (&#162;) <input name="price_cents" type="number" min="0" value="0" /></label>
    <label style="flex:1;">Stock <input name="stock" type="number" min="0" /></label>
  </div>
  <label><input type="checkbox" name="active" checked /> Active</label>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/admin/store/catalog">Save product</button>
</form>
</div>
''',
  'driver_ledger': '''
<div class="driver-ledger">
<h4 style="margin:0 0 8px;">Driver Shifts</h4>
{{#each shifts.shifts}}
<div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">
  <span><strong>{{label}}</strong> · {{role}}</span><span>{{starts_at}} → {{ends_at}}{{#if note}} · {{note}}{{/if}}</span>
</div>
{{else}}<p style="opacity:0.6;font-size:0.82rem;">No shifts scheduled.</p>{{/each}}
<h4 style="margin:16px 0 8px;">Ledger Entries</h4>
{{#each entries.entries}}
<div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">
  <span>{{memo}} <em>({{ref_type}})</em></span><span>{{posted_at}}</span>
</div>
{{else}}<p style="opacity:0.6;font-size:0.82rem;">No entries posted.</p>{{/each}}
</div>
''',
  'floorplan': '''
<svg viewBox="0 0 100 64" style="width:100%;height:auto;display:block;background:#0d1117;border-radius:8px;">
<text x="2" y="1.8" fill="#7dd3fc" font-size="2.6" font-family="sans-serif" font-weight="bold">COLD STORAGE</text>
<text x="2" y="27.5" fill="#86efac" font-size="2.6" font-family="sans-serif" font-weight="bold">STORAGE UNITS</text>
<text x="2" y="45.5" fill="#fbbf24" font-size="2.6" font-family="sans-serif" font-weight="bold">RV YARD</text>
<rect x="48" y="15" width="24" height="10" rx="1.5" fill="#1e293b" stroke="#475569" stroke-width="0.4"/>
<text x="50" y="20.5" fill="#94a3b8" font-size="2.4" font-family="sans-serif">Office / Lobby</text>
{#each features}
{#ifeq properties.name FZ-2 Walk-in Bay}<g>
<rect x="2" y="3" width="44" height="22" rx="1.5" stroke="#94a3b8" stroke-width="0.4"
  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>
<text x="3.0" y="6.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} · {{properties.size}}</text>
<text x="3.0" y="9.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}¢/mo</text>
{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body='{"sku":"cold-bay","qty":1}' style="cursor:pointer;">
<rect x="3.0" y="21.0" width="42" height="3.4" rx="0.8" fill="#16a34a"/>
<text x="24.0" y="23.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}
{{#ifeq properties.status occupied}}<text x="24.0" y="17.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}
</g>{{/ifeq}}{#ifeq properties.name FZ-1 Meat Locker}<g>
<rect x="48" y="3" width="24" height="10" rx="1.5" stroke="#94a3b8" stroke-width="0.4"
  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>
<text x="49.0" y="6.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} · {{properties.size}}</text>
<text x="49.0" y="9.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}¢/mo</text>
{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body='{"sku":"cold-quarter","qty":1}' style="cursor:pointer;">
<rect x="49.0" y="9.0" width="22" height="3.4" rx="0.8" fill="#16a34a"/>
<text x="60.0" y="11.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}
{{#ifeq properties.status occupied}}<text x="60.0" y="11.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}
</g>{{/ifeq}}{#ifeq properties.name U-101 5x5}<g>
<rect x="2" y="29" width="18" height="14" rx="1.5" stroke="#94a3b8" stroke-width="0.4"
  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>
<text x="3.0" y="32.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} · {{properties.size}}</text>
<text x="3.0" y="35.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}¢/mo</text>
{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body='{"sku":"unit-5x5","qty":1}' style="cursor:pointer;">
<rect x="3.0" y="39.0" width="16" height="3.4" rx="0.8" fill="#16a34a"/>
<text x="11.0" y="41.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}
{{#ifeq properties.status occupied}}<text x="11.0" y="39.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}
</g>{{/ifeq}}{#ifeq properties.name U-102 10x10}<g>
<rect x="22" y="29" width="18" height="14" rx="1.5" stroke="#94a3b8" stroke-width="0.4"
  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>
<text x="23.0" y="32.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} · {{properties.size}}</text>
<text x="23.0" y="35.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}¢/mo</text>
{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body='{"sku":"unit-10x10","qty":1}' style="cursor:pointer;">
<rect x="23.0" y="39.0" width="16" height="3.4" rx="0.8" fill="#16a34a"/>
<text x="31.0" y="41.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}
{{#ifeq properties.status occupied}}<text x="31.0" y="39.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}
</g>{{/ifeq}}{#ifeq properties.name U-103 10x20}<g>
<rect x="42" y="29" width="26" height="14" rx="1.5" stroke="#94a3b8" stroke-width="0.4"
  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>
<text x="43.0" y="32.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} · {{properties.size}}</text>
<text x="43.0" y="35.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}¢/mo</text>
{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body='{"sku":"unit-10x20","qty":1}' style="cursor:pointer;">
<rect x="43.0" y="39.0" width="24" height="3.4" rx="0.8" fill="#16a34a"/>
<text x="55.0" y="41.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}
{{#ifeq properties.status occupied}}<text x="55.0" y="39.0" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}
</g>{{/ifeq}}{#ifeq properties.name RV-1 Spot A}<g>
<rect x="2" y="47" width="46" height="15" rx="1.5" stroke="#94a3b8" stroke-width="0.4"
  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>
<text x="3.0" y="50.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} · {{properties.size}}</text>
<text x="3.0" y="53.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}¢/mo</text>
{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body='{"sku":"rv-spot","qty":1}' style="cursor:pointer;">
<rect x="3.0" y="58.0" width="44" height="3.4" rx="0.8" fill="#16a34a"/>
<text x="25.0" y="60.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}
{{#ifeq properties.status occupied}}<text x="25.0" y="57.5" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}
</g>{{/ifeq}}{#ifeq properties.name RV-2 Spot B}<g>
<rect x="50" y="47" width="46" height="15" rx="1.5" stroke="#94a3b8" stroke-width="0.4"
  fill="{{#ifeq properties.status available}}#14532d{{/ifeq}}{{#ifeq properties.status occupied}}#3f3f46{{/ifeq}}{{#ifeq properties.status}}#7c2d12{{/ifeq}}"/>
<text x="51.0" y="50.5" fill="#e2e8f0" font-size="2.6" font-family="sans-serif">{{properties.name}} · {{properties.size}}</text>
<text x="51.0" y="53.5" fill="#cbd5e1" font-size="2.2" font-family="sans-serif">{{properties.price_cents}}¢/mo</text>
{{#ifeq properties.status available}}<g data-post="/store/cart/items" data-body='{"sku":"rv-spot","qty":1}' style="cursor:pointer;">
<rect x="51.0" y="58.0" width="44" height="3.4" rx="0.8" fill="#16a34a"/>
<text x="73.0" y="60.4" fill="#fff" font-size="2.2" text-anchor="middle" font-family="sans-serif">ADD TO CART</text></g>{{/ifeq}}
{{#ifeq properties.status occupied}}<text x="73.0" y="57.5" fill="#a1a1aa" font-size="2.6" text-anchor="middle" font-family="sans-serif">OCCUPIED</text>{{/ifeq}}
</g>{{/ifeq}}
{else}<text x="4" y="10" fill="#94a3b8" font-size="3" font-family="sans-serif">No units published yet.</text>{/each}
<text x="2" y="62.5" fill="#64748b" font-size="2.2" font-family="sans-serif">Green = available · Gray = occupied · Amber = cold/RV · Click ADD TO CART on an available unit</text>
</svg>
<p style="font-size:0.85rem;margin:10px 0 0;">Units are monthly rentals — added to your cart, then checkout at <a href="/cart">/cart</a>. Sign-in required to rent.</p>
''',
  'folio_view': '''
<div class="folio-view">
<h4 style="margin:0 0 8px;">My Folio — Orders &amp; Charges</h4>
{{#each orders}}
<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">
  <span><strong>#{{order_number}}</strong> · {{created_at}}</span>
  <span>{{status}} · {{total_cents}}¢</span>
</div>
{{else}}<p style="opacity:0.6;font-size:0.82rem;">No charges on your folio.</p>{{/each}}
</div>
''',
  'gate_log': '''
<div class="gate-log">
<h4 style="margin:0 0 8px;">Orders &amp; Gate Events</h4>
{{#each orders}}
<div data-form style="display:flex;justify-content:space-between;align-items:center;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">
  <span><strong>#{{order_number}}</strong> · {{guest_email}} · {{created_at}}</span>
  <span>{{status}} · {{total_cents}}¢
    {{#ifeq status pending}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-post="/admin/store/orders/{{id}}/status" data-body='{"status":"paid"}'>Mark paid</button>{{/ifeq}}
  </span>
</div>
{{else}}<p style="opacity:0.6;font-size:0.82rem;">No orders yet.</p>{{/each}}
</div>
''',
  'grant_board': '''
<div class="grant-board">
<h4 style="margin:0 0 8px;">Grant Drawdown Instances</h4>
{{#each instances}}
<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">
  <span><strong>{{subject_type}} #{{subject_id}}</strong> · {{current_stage}}</span>
  <span>{{status}} · {{updated_at}}</span>
</div>
{{else}}<p style="opacity:0.6;font-size:0.82rem;">No drawdowns.</p>{{/each}}
</div>
''',
  'housekeeping': '''
<div class="housekeeping">
<h4 style="margin:0 0 8px;">Cabin Turnover</h4>
{{#each features}}
<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">
  <span><strong>{{properties.name}}</strong> · {{properties.bed_config}}</span>
  <span>{{#ifeq properties.housekeeping_state dirty}}<span style="color:#e05555;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state cleaning}}<span style="color:#e0a030;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state inspected}}<span style="color:#4a9eff;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state ready}}<span style="color:#4af626;">{{properties.housekeeping_state}}</span>{{/ifeq}}{{#ifeq properties.housekeeping_state}}<span>{{properties.housekeeping_state}}</span>{{/ifeq}}</span>
</div>
{{else}}<p style="opacity:0.6;font-size:0.82rem;">No cabins.</p>{{/each}}
</div>
''',
  'ledger_view': '''
<div class="ledger-view">
<h4 style="margin:0 0 8px;">Trial Balance</h4>
{{#each tb.accounts}}
<div style="display:flex;justify-content:space-between;padding:5px 0;border-bottom:1px solid rgba(128,128,128,0.1);font-size:0.8rem;">
  <span><strong>{{code}}</strong> {{name}} <em>({{type}})</em></span>
  <span>{{balance_cents}}¢</span>
</div>
{{/each}}
<p style="font-size:0.78rem;opacity:0.7;margin:6px 0 14px;">Debits {{tb.total_debits_cents}}¢ · Credits {{tb.total_credits_cents}}¢ · {{#ifeq tb.balanced true}}<span style="color:#4af626;">BALANCED</span>{{/ifeq}}{{#ifeq tb.balanced false}}<span style="color:#e05555;">OUT OF BALANCE</span>{{/ifeq}}</p>
<h4 style="margin:0 0 8px;">Recent Entries</h4>
{{#each entries.entries}}
<div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.8rem;">
  <span>#{{id}} {{memo}} <em>({{ref_type}})</em></span><span>{{posted_at}}</span>
</div>
{{else}}<p style="opacity:0.6;font-size:0.82rem;">No entries.</p>{{/each}}
</div>
''',
  'odontogram': '''
<div class="odontogram">
<div style="margin-bottom:10px;">
  <label style="font-size:0.75rem;opacity:0.7;">Patient chart: </label>
  <select data-set="chart" data-refresh style="padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;">
    <option value="">Select patient…</option>
    {{#each charts.items}}<option value="{{id}}">{{label}}</option>{{/each}}
  </select>
</div>
{{#if chart.item}}
<div style="border:2px solid #334155;border-radius:8px;padding:10px;background:#111827;">
  <div style="display:flex;justify-content:space-between;gap:8px;">
    <div style="display:flex;flex-direction:column;gap:3px;">
      <div style="display:flex;gap:3px;"><div data-var="tooth=18" title="Tooth 18" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 18}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.18}}<span>{{chart.fields.odontogram.18}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=17" title="Tooth 17" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 17}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.17}}<span>{{chart.fields.odontogram.17}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=16" title="Tooth 16" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 16}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.16}}<span>{{chart.fields.odontogram.16}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=15" title="Tooth 15" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 15}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.15}}<span>{{chart.fields.odontogram.15}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=14" title="Tooth 14" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 14}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.14}}<span>{{chart.fields.odontogram.14}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=13" title="Tooth 13" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 13}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.13}}<span>{{chart.fields.odontogram.13}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=12" title="Tooth 12" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 12}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.12}}<span>{{chart.fields.odontogram.12}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=11" title="Tooth 11" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 11}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.11}}<span>{{chart.fields.odontogram.11}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div></div>
      <div style="display:flex;gap:3px;"><div data-var="tooth=48" title="Tooth 48" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 48}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.48}}<span>{{chart.fields.odontogram.48}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=47" title="Tooth 47" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 47}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.47}}<span>{{chart.fields.odontogram.47}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=46" title="Tooth 46" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 46}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.46}}<span>{{chart.fields.odontogram.46}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=45" title="Tooth 45" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 45}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.45}}<span>{{chart.fields.odontogram.45}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=44" title="Tooth 44" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 44}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.44}}<span>{{chart.fields.odontogram.44}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=43" title="Tooth 43" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 43}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.43}}<span>{{chart.fields.odontogram.43}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=42" title="Tooth 42" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 42}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.42}}<span>{{chart.fields.odontogram.42}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=41" title="Tooth 41" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 41}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.41}}<span>{{chart.fields.odontogram.41}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div></div>
    </div>
    <div style="display:flex;flex-direction:column;gap:3px;">
      <div style="display:flex;gap:3px;"><div data-var="tooth=21" title="Tooth 21" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 21}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.21}}<span>{{chart.fields.odontogram.21}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=22" title="Tooth 22" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 22}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.22}}<span>{{chart.fields.odontogram.22}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=23" title="Tooth 23" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 23}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.23}}<span>{{chart.fields.odontogram.23}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=24" title="Tooth 24" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 24}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.24}}<span>{{chart.fields.odontogram.24}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=25" title="Tooth 25" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 25}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.25}}<span>{{chart.fields.odontogram.25}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=26" title="Tooth 26" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 26}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.26}}<span>{{chart.fields.odontogram.26}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=27" title="Tooth 27" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 27}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.27}}<span>{{chart.fields.odontogram.27}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=28" title="Tooth 28" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 28}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.28}}<span>{{chart.fields.odontogram.28}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div></div>
      <div style="display:flex;gap:3px;"><div data-var="tooth=31" title="Tooth 31" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 31}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.31}}<span>{{chart.fields.odontogram.31}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=32" title="Tooth 32" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 32}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.32}}<span>{{chart.fields.odontogram.32}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=33" title="Tooth 33" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 33}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.33}}<span>{{chart.fields.odontogram.33}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=34" title="Tooth 34" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 34}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.34}}<span>{{chart.fields.odontogram.34}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=35" title="Tooth 35" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 35}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.35}}<span>{{chart.fields.odontogram.35}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=36" title="Tooth 36" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 36}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.36}}<span>{{chart.fields.odontogram.36}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=37" title="Tooth 37" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 37}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.37}}<span>{{chart.fields.odontogram.37}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div><div data-var="tooth=38" title="Tooth 38" style="cursor:pointer;min-width:30px;height:34px;border:1px solid #475569;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:0.7rem;background:{{#ifeq tooth 38}}#1e3a5f{{/ifeq}};color:#e2e8f0;">{{#if chart.fields.odontogram.38}}<span>{{chart.fields.odontogram.38}}</span>{{else}}<span style="opacity:0.3">·</span>{{/if}}</div></div>
    </div>
  </div>
  <div style="display:flex;justify-content:space-between;font-size:0.6rem;opacity:0.5;margin-top:4px;"><span>RIGHT</span><span>LEFT</span></div>
</div>
{{#if tooth}}
<div style="margin-top:10px;padding:8px;border:1px solid #334155;border-radius:6px;">
  <div style="font-size:0.75rem;margin-bottom:6px;">Tooth <strong>{{tooth}}</strong> — set condition:</div>
  <div style="display:flex;gap:6px;flex-wrap:wrap;">
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body='{"fields_merge":{"odontogram":{"{{tooth}}":"MOD"}}}'>Filling</button><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body='{"fields_merge":{"odontogram":{"{{tooth}}":"AMALGAM"}}}'>Amalgam</button><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body='{"fields_merge":{"odontogram":{"{{tooth}}":"CROWN"}}}'>Crown</button><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body='{"fields_merge":{"odontogram":{"{{tooth}}":"SEAL"}}}'>Sealant</button><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body='{"fields_merge":{"odontogram":{"{{tooth}}":"MISS"}}}'>Missing</button><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PATCH" data-post="/vault/items/{{chart.item.id}}" data-body='{"fields_merge":{"odontogram":{"{{tooth}}":null}}}'>Clear</button>
  </div>
</div>
{{/if}}
<p style="font-size:0.72rem;opacity:0.6;margin-top:8px;">Chart fields are vault-encrypted; odontogram is a restricted field.</p>
{{else}}
<p style="opacity:0.6;font-size:0.85rem;">Select a patient chart to open the odontogram.</p>
{{/if}}
</div>
''',
  'asset_library': '''
<div>
  <details style="margin-bottom:12px;">
    <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">+ Upload asset</summary>
    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">
      <input type="file" name="file" data-file="file" style="width:100%;margin-bottom:6px;">
      <input type="text" name="title" placeholder="Title" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <input type="text" name="tags" placeholder="Tags (comma separated)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <input type="text" name="description" placeholder="Description (optional)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-upload="/library/upload">Upload</button>
    </div>
  </details>

  {{#each assets.assets}}
  <div style="display:flex;align-items:center;gap:10px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);">
    <div style="flex-shrink:0;width:40px;height:40px;border-radius:6px;background:rgba(128,128,128,0.12);display:flex;align-items:center;justify-content:center;font-size:0.65rem;text-transform:uppercase;">
      {{#ifeq kind image}}img{{else}}{{kind}}{{/ifeq}}
    </div>
    <div style="flex:1;min-width:0;">
      <div style="font-size:0.85rem;font-weight:600;">{{title}}</div>
      <div style="font-size:0.72rem;opacity:0.65;">
        {{filename}} · {{kind}}{{#each tags}} · {{this}}{{/each}}
      </div>
    </div>
    <a class="tendrilmesh-btn tendrilmesh-btn-sm" href="{{path}}" target="_blank" rel="noopener" style="text-decoration:none;">Open</a>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
      data-method="DELETE" data-confirm="Delete this asset? The file stays on disk." data-post="/content/library/{{slug}}">Delete</button>
  </div>
  {{else}}
  <p style="opacity:0.6;">No assets yet — upload the scattered images, articles and documents here.</p>
  {{/each}}
</div>
''',
  'release_dates': '''
<div>
  <details style="margin-bottom:12px;">
    <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">+ Add release date</summary>
    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">
      <input type="text" name="title" placeholder="Title (e.g. Issue 12, Special edition)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <input type="date" name="date" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <input type="text" name="edition" placeholder="Edition label (optional, e.g. colour)" style="width:100%;margin-bottom:8px;box-sizing:border-box;">
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/content/releases">Add release</button>
    </div>
  </details>

  {{#each items.items}}
  <div data-form style="display:flex;align-items:center;gap:8px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);flex-wrap:wrap;">
    <div style="flex:1;min-width:140px;">
      <div style="font-size:0.85rem;font-weight:600;">{{title}}</div>
      <div style="font-size:0.72rem;opacity:0.65;">
        {{date}}{{#if edition}} · {{edition}}{{/if}}{{#if status}} · {{status}}{{/if}}
      </div>
    </div>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
      data-method="DELETE" data-confirm="Delete this release date?" data-post="/content/releases/{{slug}}">Delete</button>
  </div>
  {{else}}
  <p style="opacity:0.6;">No release dates yet — the countdown shows “coming soon” until you add the next issue.</p>
  {{/each}}
</div>
''',
  'pencraft_board': '''
<div>
  <details style="margin-bottom:14px;">
    <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">+ New document</summary>
    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">
      <input type="text" name="title" placeholder="Title" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <select name="kind" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
        <option value="article">Article</option>
        <option value="artwork">Artwork</option>
        <option value="letter">Letter</option>
        <option value="photo">Photo</option>
        <option value="column">Column</option>
        <option value="want_ad">Want ad</option>
        <option value="crossword">Crossword</option>
        <option value="doodle">Doodle</option>
        <option value="retraction">Retraction</option>
        <option value="other">Other</option>
      </select>
      <input type="text" name="assigned_to" placeholder="Assign to (name/email, optional)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <input type="text" name="media" placeholder="Media URLs, comma-separated (artwork/photo/doodle)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <textarea name="body" placeholder="Draft text or caption…" rows="5" style="width:100%;margin-bottom:8px;box-sizing:border-box;"></textarea>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/pencraft/docs">Create draft</button>
    </div>
  </details>

  <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:10px;">
    {{#each board.draft}}
    <div style="padding:8px;border:1px solid rgba(128,128,128,0.2);border-radius:6px;">
      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>
      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">
        {{kind}}{{#if word_count}} · {{word_count}}w{{/if}}{{#if by_name}} · {{by_name}}{{/if}}{{#if assigned_to}} → {{assigned_to}}{{/if}}
      </div>
      <div style="display:flex;gap:4px;flex-wrap:wrap;">
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/pencraft/docs/{{slug}}/submit">Submit</button>
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="DELETE" data-confirm="Delete this draft?" data-post="/pencraft/docs/{{slug}}">✕</button>
      </div>
    </div>
    {{/each}}

    {{#each board.in_review}}
    <div style="padding:8px;border:1px solid rgba(200,160,40,0.45);border-radius:6px;">
      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>
      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">
        {{kind}}{{#if word_count}} · {{word_count}}w{{/if}}{{#if by_name}} · {{by_name}}{{/if}}
      </div>
      <div style="display:flex;gap:4px;flex-wrap:wrap;">
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/pencraft/docs/{{slug}}/approve">Approve</button>
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-prompt="What needs to change?" data-prompt-field="note" data-post="/pencraft/docs/{{slug}}/request-changes">Changes</button>
      </div>
    </div>
    {{/each}}

    {{#each board.approved}}
    <div style="padding:8px;border:1px solid rgba(60,160,80,0.45);border-radius:6px;">
      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>
      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">
        {{kind}}{{#if reviewed_by}} · ✓ {{reviewed_by}}{{/if}}
      </div>
      <div style="display:flex;gap:4px;flex-wrap:wrap;">
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/pencraft/docs/{{slug}}/publish">Publish</button>
      </div>
    </div>
    {{/each}}

    {{#each board.published}}
    <div style="padding:8px;border:1px solid rgba(128,128,128,0.2);border-radius:6px;opacity:0.85;">
      <div style="font-size:0.82rem;font-weight:600;">{{title}}</div>
      <div style="font-size:0.7rem;opacity:0.6;margin:2px 0 6px;">
        {{kind}}{{#if word_count}} · {{word_count}}w{{/if}}{{#if reviewed_by}} · ✓ {{reviewed_by}}{{/if}}
      </div>
    </div>
    {{/each}}
  </div>
  {{#if board.draft}}{{else}}{{#if board.in_review}}{{else}}{{#if board.approved}}{{else}}{{#if board.published}}{{else}}
  <p style="opacity:0.6;">No documents yet — create the first draft above.</p>
  {{/if}}{{/if}}{{/if}}{{/if}}

  <h3 style="margin:18px 0 8px;font-size:0.9rem;">Issues</h3>
  <details style="margin-bottom:10px;">
    <summary class="tendrilmesh-btn tendrilmesh-btn-sm" style="display:inline-block;cursor:pointer;">+ New issue</summary>
    <div data-form style="margin-top:8px;padding:10px;border:1px solid rgba(128,128,128,0.25);border-radius:6px;">
      <input type="text" name="title" placeholder="Issue title (e.g. Issue 12)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <input type="date" name="release_date" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <input type="text" name="edition" placeholder="Edition (e.g. colour, b&w)" style="width:100%;margin-bottom:6px;box-sizing:border-box;">
      <textarea name="notes" placeholder="Notes for the printer / layout" rows="2" style="width:100%;margin-bottom:8px;box-sizing:border-box;"></textarea>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-post="/pencraft/issues">Create issue</button>
    </div>
  </details>

  {{#each issues.issues}}
  <div data-form style="padding:10px;border:1px solid rgba(128,128,128,0.2);border-radius:8px;margin-bottom:10px;">
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;">
      <strong style="font-size:0.85rem;">{{title}}</strong>
      <span style="font-size:0.75rem;opacity:0.65;">
        {{status}}{{#if release_date}} · {{release_date}}{{/if}}{{#if edition}} · {{edition}}{{/if}}
      </span>
    </div>
    {{#if notes}}<div style="font-size:0.72rem;opacity:0.6;margin:3px 0;">{{notes}}</div>{{/if}}

    <div style="font-size:0.72rem;opacity:0.6;margin:8px 0 4px;">
      Contents — drag (or focus a row and Alt+&uarr;/&darr;) to set page order, then Save:
    </div>
    <div data-sortable data-sort-name="items" style="border:1px dashed rgba(128,128,128,0.3);border-radius:6px;min-height:34px;">
      {{#each resolved}}
      <div data-sort-item="{{slug}}" draggable="true" tabindex="0"
        style="display:flex;align-items:center;gap:8px;padding:6px 8px;border-bottom:1px solid rgba(128,128,128,0.12);font-size:0.8rem;">
        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">
          {{title}} <span style="opacity:0.55;">· {{kind}} · {{status}}</span>
        </span>
        <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm"
          data-method="DELETE" data-confirm="Remove from this issue?" data-post="/pencraft/issues/{{issue_slug}}/items/{{slug}}">✕</button>
      </div>
      {{else}}
      <div style="padding:8px;font-size:0.75rem;opacity:0.55;">No documents yet — add approved or published pieces below.</div>
      {{/each}}
    </div>

    <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-top:8px;">
      <select data-change-post="/pencraft/issues/{{slug}}/items" data-change-field="doc"
        style="flex:1;min-width:160px;padding:4px 6px;font-size:0.78rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
        <option value="">+ Add document…</option>
        {{#each available}}<option value="{{slug}}">{{title}} ({{kind}})</option>{{/each}}
      </select>
      <select name="status" style="padding:4px 6px;font-size:0.78rem;">
        <option value="planning"{{#ifeq status planning}} selected{{/ifeq}}>planning</option>
        <option value="assembling"{{#ifeq status assembling}} selected{{/ifeq}}>assembling</option>
        <option value="locked"{{#ifeq status locked}} selected{{/ifeq}}>locked</option>
        <option value="released"{{#ifeq status released}} selected{{/ifeq}}>released</option>
      </select>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect data-method="PUT" data-post="/pencraft/issues/{{slug}}">Save</button>
      <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="DELETE" data-confirm="Delete this issue? Documents are kept." data-post="/pencraft/issues/{{slug}}">Delete</button>
    </div>
  </div>
  {{else}}<p style="opacity:0.6;font-size:0.85rem;">No issues yet.</p>{{/each}}
</div>
''',
  'order_list': '''
<div class="order-list">
{{#each orders.orders}}
<div data-form style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.18);">
  <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;">
    <strong style="font-size:0.9rem;">{{order_number}}</strong>
    <span style="font-size:0.85rem;opacity:0.85;">{{total_cents}} &#162; {{currency}}</span>
  </div>
  <div style="font-size:0.75rem;opacity:0.65;margin:2px 0 6px;">
    {{status}} &middot; {{created_at}}{{#if po_number}} &middot; PO {{po_number}}{{/if}}
  </div>
  <div style="display:flex;gap:6px;align-items:center;">
    <select name="status" style="padding:4px 8px;font-size:0.8rem;">
      <option value="pending"{{#ifeq status pending}} selected{{/ifeq}}>pending</option>
      <option value="paid"{{#ifeq status paid}} selected{{/ifeq}}>paid</option>
      <option value="fulfilled"{{#ifeq status fulfilled}} selected{{/ifeq}}>fulfilled</option>
      <option value="refunded"{{#ifeq status refunded}} selected{{/ifeq}}>refunded</option>
      <option value="cancelled"{{#ifeq status cancelled}} selected{{/ifeq}}>cancelled</option>
    </select>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-collect
      data-method="PUT" data-post="/admin/store/orders/{{id}}/status">Save</button>
  </div>
</div>
{{else}}<p style="opacity:0.7;font-size:0.85rem;">No orders yet.</p>{{/each}}
</div>
''',
  'recall_list': '''
<div class="recall-list">
<h4 style="margin:0 0 8px;">Patient Workflow Instances</h4>
{{#each instances}}
<div style="display:flex;justify-content:space-between;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.82rem;">
  <span><strong>{{subject_type}} #{{subject_id}}</strong> · {{current_stage}}</span>
  <span>{{status}} · {{updated_at}}</span>
</div>
{{else}}<p style="opacity:0.6;font-size:0.82rem;">No instances.</p>{{/each}}
</div>
''',
  'store_cart': '''
<div class="store-cart">
{{#each items}}
<div data-form style="display:flex;justify-content:space-between;align-items:center;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.85rem;gap:8px;">
  <span style="flex:1;"><strong>{{item.name}}</strong> · {{line_total_cents}}¢</span>
  <input name="qty" type="number" min="0" value="{{qty}}" style="width:56px;padding:4px;border-radius:6px;border:1px solid rgba(128,128,128,0.3);background:transparent;color:inherit;">
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PATCH" data-post="/store/cart/items/{{id}}" data-collect>Update</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="DELETE" data-post="/store/cart/items/{{id}}">Remove</button>
</div>
{{else}}<p style="opacity:0.6;font-size:0.85rem;">Your cart is empty — pick a unit on the <a href="/units">floorplan</a>.</p>{{/each}}
<p style="font-size:0.9rem;margin:10px 0;">Subtotal: <strong>{{subtotal_cents}}¢</strong></p>
<form data-form="checkout" style="display:flex;flex-direction:column;gap:8px;max-width:340px;">
  <input name="guest_email" type="email" placeholder="Email for receipt" style="padding:7px;border-radius:6px;border:1px solid rgba(128,128,128,0.3);background:transparent;color:inherit;">
  <button type="button" class="tendrilmesh-btn" data-post="/store/checkout" data-collect data-confirm="Place this order?">Checkout</button>
</form>
</div>
''',  'node_console': '''
<div class="nc-wrap" style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  <div class="nc-head" style="display:flex;align-items:center;gap:10px;padding:12px 16px 10px;border-bottom:1px solid var(--border,rgba(128,128,128,0.2));flex-wrap:wrap;">
    <strong style="font-size:0.95rem;">Node Console</strong>
    <select data-set="node" data-cycle data-refresh style="flex:1;min-width:180px;max-width:320px;padding:4px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;" title="Pick a node — ArrowUp/ArrowDown cycles">
      <option value="">Select a node…</option>
      {{#each nodes.nodes}}
        <option value="{{id}}">{{display_name}} — {{address}}</option>
      {{else}}
        <option value="" disabled>No remote-admin nodes online</option>
      {{/each}}
    </select>
    <span style="font-size:0.75rem;opacity:0.6;">surrogate admin · signed proxy</span>
  </div>

  <div class="nc-tabs" style="display:flex;gap:4px;padding:8px 16px 0;flex-wrap:wrap;">
    <button type="button" class="tab-button active" data-tab="overview">Overview</button>
    <button type="button" class="tab-button" data-tab="traffic">Traffic</button>
    <button type="button" class="tab-button" data-tab="village">Village</button>
    <button type="button" class="tab-button" data-tab="users">Users</button>
    <button type="button" class="tab-button" data-tab="messages">Messages</button>
    <button type="button" class="tab-button" data-tab="comments">Comments</button>
    <button type="button" class="tab-button" data-tab="subs">Subscribers</button>
    <button type="button" class="tab-button" data-tab="reports">Reports</button>
    <button type="button" class="tab-button" data-tab="diag">Diagnostics</button>
  </div>

  <div class="nc-body" style="flex:1;overflow-y:auto;padding:12px 16px;">

    <div data-tab-pane="overview">
      <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:10px;margin-bottom:14px;">
        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">
          <div style="font-size:1.4rem;font-weight:700;">{{overview.pageviews}}</div>
          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Pageviews</div>
        </div>
        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">
          <div style="font-size:1.4rem;font-weight:700;">{{overview.unique_sessions}}</div>
          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Sessions</div>
        </div>
        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">
          <div style="font-size:1.4rem;font-weight:700;">{{users.total}}</div>
          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Users</div>
        </div>
        <div class="nc-stat" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:10px 12px;">
          <div style="font-size:1.4rem;font-weight:700;">{{reports.open_count}}</div>
          <div style="font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.05em;">Open reports</div>
        </div>
      </div>
      <h5 class="nc-sub" style="margin:0 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Top pages</h5>
      {{#each overview.top_pages}}
        <div style="display:flex;justify-content:space-between;padding:4px 0;border-bottom:1px solid rgba(128,128,128,0.12);font-size:0.82rem;">
          <span>{{page_slug}}</span><span style="opacity:0.7;">{{views}}</span>
        </div>
      {{else}}<p style="opacity:0.6;">No analytics yet.</p>{{/each}}
    </div>

    <div data-tab-pane="traffic" style="display:none;">
      {{#if summary.traffic}}
      <h5 class="nc-sub" style="margin:0 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Traffic (24h)</h5>
      <div class="village-stats" style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px;">
        <span class="village-chip">requests: {{summary.traffic.requests}}</span>
        <span class="village-chip">visitors: {{summary.traffic.visitors}}</span>
        <span class="village-chip">bandwidth: {{summary.traffic.bandwidth}}</span>
        <span class="village-chip">errors: {{summary.traffic.errors}}</span>
      </div>
      {{#each summary.traffic.pages}}
      <div class="village-hint" style="margin-top:4px;">• {{label}} — {{count}}</div>
      {{/each}}
      {{else}}
      <p style="opacity:0.6;">Traffic stats unavailable for this node.</p>
      {{/if}}
    </div>

    <div data-tab-pane="village" style="display:none;">
      {{#if summary.village}}
      <h5 class="nc-sub" style="margin:0 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Village — {{summary.village.name}}</h5>
      <div class="village-stats" style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px;">
        <span class="village-chip">hosted: {{#if summary.village.hosted}}yes{{else}}no{{/if}}</span>
        <span class="village-chip">members: {{summary.village.member_count}}</span>
        {{#if summary.village.geo_label}}<span class="village-chip">geo: {{summary.village.geo_label}}</span>{{/if}}
      </div>
      {{#each summary.village.vitals}}
      <div style="display:flex;align-items:center;gap:6px;margin-bottom:4px;">
        <span style="width:52px;" class="village-hint">{{key}}</span>
        <div style="flex:1;background:#3a3f44;border-radius:3px;height:8px;overflow:hidden;">
          <div style="height:8px;border-radius:3px;width:{{pct}}%;background:{{color}};"></div>
        </div>
      </div>
      {{/each}}

      {{#if summary.village.members}}
      <h5 class="nc-sub" style="margin:14px 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Village members ({{summary.village.members.length}})</h5>
      {{#each summary.village.members}}
      <div style="display:flex;gap:8px;align-items:center;padding:2px 0;">
        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>
        <select class="form-select" style="width:auto;" data-method="POST" data-change-field="role" data-change-post="/admin/remote/nodes/{{node}}/proxy/village/role/{{user_id}}">
          {{#each role_options}}<option value="{{value}}"{{#if selected}} selected{{/if}}>{{value}}</option>{{/each}}
        </select>
      </div>
      {{/each}}
      {{/if}}

      {{#if summary.village.petitions}}
      <h5 class="nc-sub" style="margin:14px 0 8px;font-size:0.8rem;text-transform:uppercase;letter-spacing:0.05em;opacity:0.7;">Pending petitions ({{summary.village.petitions.length}})</h5>
      {{#each summary.village.petitions}}
      <div style="display:flex;gap:6px;align-items:center;padding:2px 0;">
        <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{label}}</span>
        <button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/petitions/{{id}}/approve">✓</button>
        <button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/petitions/{{id}}/deny">✗</button>
      </div>
      {{/each}}
      {{/if}}

      <div style="margin-top:10px;display:flex;gap:6px;flex-wrap:wrap;">
        {{#ifeq summary.village.hosted true}}{{else}}<button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/host" data-body='{"hosted":true}'>Host village</button>{{/ifeq}}
        {{#ifeq summary.village.hosted true}}<button type="button" class="village-btn" data-post="/admin/remote/nodes/{{node}}/proxy/village/host" data-body='{"hosted":false}'>Unhost village</button>{{/ifeq}}
        <button type="button" class="village-btn" data-prompt="Invite village member by email:" data-prompt-field="email" data-post="/admin/remote/nodes/{{node}}/proxy/village/invite">Invite</button>
        <button type="button" class="village-btn" data-confirm="Reset the village geomap?" data-post="/admin/remote/nodes/{{node}}/proxy/village/reset" data-body='{"confirm":"reset-geomap"}'>Reset geomap</button>
        <button type="button" class="village-btn" data-confirm="Reseed the village world?" data-post="/admin/remote/nodes/{{node}}/proxy/village/reseed" data-body='{"confirm":"reseed-world"}'>Reseed world</button>
      </div>
      {{else}}
      <p style="opacity:0.6;">No village data on this node.</p>
      {{/if}}
    </div>

    <div data-tab-pane="users" style="display:none;">
      <div style="display:flex;gap:8px;margin-bottom:10px;align-items:center;">
        <input data-set="uq" data-refresh placeholder="Search users…" style="flex:1;max-width:280px;padding:5px 9px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
        <span style="font-size:0.78rem;opacity:0.65;">{{users.total}} user(s)</span>
      </div>
      {{#each users.data}}
        <div class="nc-user" style="display:flex;align-items:center;gap:10px;padding:8px 0;border-bottom:1px solid rgba(128,128,128,0.15);flex-wrap:wrap;">
          <div style="flex:1;min-width:180px;">
            <strong style="font-size:0.88rem;">{{name}}</strong>
            <span style="opacity:0.65;font-size:0.8rem;"> · {{email}}</span>
          </div>
          <span style="font-size:0.75rem;opacity:0.6;">{{role}}</span>
          <select data-method="PUT" data-change-post="/admin/remote/nodes/{{node}}/proxy/users/{{id}}/role" data-change-field="role" style="padding:3px 6px;font-size:0.75rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
            {{#each role_options}}<option value="{{value}}"{{#ifeq selected true}} selected{{/ifeq}}>{{value}}</option>{{/each}}
          </select>
        </div>
      {{else}}<p style="opacity:0.6;">No users.</p>{{/each}}
    </div>

    <div data-tab-pane="messages" style="display:none;">
      <select data-set="mstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
        <option value="new">New</option>
        <option value="read">Read</option>
        <option value="archived">Archived</option>
        <option value="">All</option>
      </select>
      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">{{messages.total}} message(s)</p>
      {{#each messages.data}}
        <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">
          <div style="display:flex;justify-content:space-between;gap:8px;">
            <strong>{{name}} &lt;{{email}}&gt;</strong>
            <span>{{subject}}</span>
          </div>
          <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>
          <div style="display:flex;gap:6px;flex-wrap:wrap;">
            {{#ifeq status new}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"read"}' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark read</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"archived"}' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}
            {{#ifeq status read}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"new"}' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark new</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"archived"}' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Archive</button>{{/ifeq}}
            {{#ifeq status archived}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"new"}' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark new</button>
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"read"}' data-post="/admin/remote/nodes/{{node}}/proxy/admin/messages/{{id}}/status">Mark read</button>{{/ifeq}}
          </div>
        </div>
      {{else}}<p style="opacity:0.6;">No messages.</p>{{/each}}
    </div>

    <div data-tab-pane="comments" style="display:none;">
      <select data-set="cstatus" data-refresh style="margin-bottom:8px;padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
        <option value="pending">Pending</option>
        <option value="approved">Approved</option>
        <option value="rejected">Rejected</option>
        <option value="spam">Spam</option>
        <option value="">All</option>
      </select>
      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">{{comments.total}} comment(s)</p>
      {{#each comments.data}}
        <div style="padding:10px 0;border-bottom:1px solid rgba(128,128,128,0.2);">
          <div style="display:flex;justify-content:space-between;gap:8px;">
            <strong>{{author_name}} on {{collection}}/{{slug}}</strong>
            <span style="font-size:0.78rem;opacity:0.65;">{{date_label}}</span>
          </div>
          <p style="margin:6px 0;white-space:pre-wrap;">{{body}}</p>
          <div style="display:flex;gap:6px;flex-wrap:wrap;">
            {{#ifeq status approved}}{{else}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"approved"}' data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}/status">Approve</button>{{/ifeq}}
            {{#ifeq status rejected}}{{else}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"rejected"}' data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}/status">Reject</button>{{/ifeq}}
            {{#ifeq status spam}}{{else}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"spam"}' data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}/status">Spam</button>{{/ifeq}}
            <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" style="color:#e07a7a;" data-method="DELETE" data-post="/admin/remote/nodes/{{node}}/proxy/admin/comments/{{id}}" data-confirm="Delete this comment?">Delete</button>
          </div>
        </div>
      {{else}}<p style="opacity:0.6;">No comments.</p>{{/each}}
    </div>

    <div data-tab-pane="subs" style="display:none;">
      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">{{subs.subscribers.length}} subscriber(s)</p>
      {{#each subs.subscribers}}
        <div style="display:flex;justify-content:space-between;gap:8px;padding:7px 0;border-bottom:1px solid rgba(128,128,128,0.15);font-size:0.85rem;">
          <span><strong>{{name}}</strong> <span style="opacity:0.65;">&lt;{{email}}&gt;</span></span>
          <span style="opacity:0.6;font-size:0.78rem;">{{date_label}}{{#if source}} · {{source}}{{/if}}</span>
        </div>
      {{else}}<p style="opacity:0.6;">No subscribers yet.</p>{{/each}}
    </div>

    <div data-tab-pane="reports" style="display:none;">
      <div style="display:flex;align-items:center;gap:8px;margin-bottom:10px;">
        <strong style="font-size:0.85rem;">Social Reports</strong>
        {{#if reports.open_count}}<span style="background:#c0392b;color:#fff;border-radius:999px;padding:1px 9px;font-size:0.72rem;font-weight:600;">{{reports.open_count}} open</span>{{/if}}
        <select data-set="rall" data-refresh style="margin-left:auto;padding:4px 8px;font-size:0.78rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <option value="">Open only</option>
          <option value="1">All reports</option>
        </select>
      </div>
      {{#each reports.reports}}
        <div class="nc-report" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:12px 14px;margin-bottom:10px;{{#if reviewed}}opacity:0.65;{{/if}}">
          <div style="display:flex;align-items:flex-start;justify-content:space-between;gap:10px;">
            <div style="min-width:0;">
              <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
                {{#if reason}}<span style="font-size:0.72rem;font-weight:600;text-transform:uppercase;letter-spacing:0.04em;background:rgba(192,57,43,0.12);color:#d0604f;border-radius:5px;padding:2px 7px;">{{reason}}</span>{{/if}}
                {{#if reviewed}}<span style="font-size:0.72rem;opacity:0.7;">reviewed</span>{{/if}}
                {{#if post_deleted}}<span style="font-size:0.72rem;opacity:0.7;">post deleted</span>{{/if}}
              </div>
              <div style="margin-top:6px;font-size:0.8rem;opacity:0.85;">post by <strong>{{author_name}}</strong> · reported by {{reporter_name}} · {{date_label}}</div>
            </div>
            <div style="flex-shrink:0;">
              {{#ifeq reviewed false}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/admin/remote/nodes/{{node}}/proxy/social/admin/reports/{{id}}/resolve" data-confirm="Mark this report as reviewed?">Resolve</button>{{else}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/admin/remote/nodes/{{node}}/proxy/social/admin/reports/{{id}}/reopen">Reopen</button>{{/ifeq}}
            </div>
          </div>
          {{#if post_excerpt}}<p style="margin:8px 0 0;white-space:pre-wrap;line-height:1.45;opacity:0.9;">{{post_excerpt}}</p>{{/if}}
        </div>
      {{else}}<p style="opacity:0.6;">No open reports.</p>{{/each}}
    </div>

    <div data-tab-pane="diag" style="display:none;">
      <p style="font-size:0.78rem;opacity:0.65;margin-bottom:8px;">ran {{diag.ran_at}} · {{diag.node}}</p>
      {{#each diag.checks}}
        <div style="display:flex;gap:8px;align-items:baseline;padding:5px 0;border-bottom:1px solid rgba(128,128,128,0.12);font-size:0.82rem;">
          <span style="font-weight:700;min-width:16px;">{{#ifeq status pass}}✓{{else}}✗{{/ifeq}}</span>
          <span style="min-width:170px;"><strong>{{name}}</strong></span>
          <span style="opacity:0.75;">{{detail}}</span>
        </div>
      {{else}}<p style="opacity:0.6;">No diagnostics.</p>{{/each}}
    </div>

  </div>
</div>
''',
  'website_requests': '''
<div class="tab-container" style="display:flex;gap:4px;margin-bottom:12px;">
  <button type="button" class="tab-button active" data-tab="pending">Pending</button>
  <button type="button" class="tab-button" data-tab="provisioned">Provisioned</button>
  <button type="button" class="tab-button" data-tab="rejected">Rejected</button>
  <button type="button" class="tab-button" data-tab="all">All</button>
</div>

<div data-tab-pane="pending">
  {{#each pending.data}}
  <div class="content-item" style="margin-bottom:10px;">
    <div class="content-item-title">{{business_name}} · {{website_type}}</div>
    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; · status: {{status}}</div>
    {{#if requested_config}}
    <div class="content-item-meta">
      {{#each requested_config.pages}}<span class="wr-tag">{{this}}</span> {{/each}}
      {{#each requested_config.features}}<span class="wr-tag">{{this}}</span> {{/each}}
      {{#if requested_config.plan}}plan: {{requested_config.plan}}{{/if}}
    </div>
    {{/if}}
    {{#if website.domain}}<div class="content-item-meta">Provisioned: {{website.domain}} ({{website.status}})</div>{{/if}}
    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}
    <div style="display:flex;gap:8px;margin-top:8px;">
      <button type="button" class="btn-primary btn-small"
        data-method="PUT" data-post="/admin/website-requests/{{id}}/approve"
        data-prompt="Domain for the provisioned site:"
        data-prompt-field="domain">✔ Approve</button>
      <button type="button" class="btn-danger btn-small"
        data-method="PUT" data-post="/admin/website-requests/{{id}}/reject"
        data-prompt="Reason for rejection (optional):"
        data-prompt-field="notes">✖ Reject</button>
    </div>
  </div>
  {{else}}
  <div class="content-item-meta">No pending requests.</div>
  {{/each}}
</div>

<div data-tab-pane="provisioned" style="display:none;">
  {{#each provisioned.data}}
  <div class="content-item" style="margin-bottom:10px;">
    <div class="content-item-title">{{business_name}} · {{website_type}}</div>
    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; · status: {{status}}</div>
    {{#if website.domain}}<div class="content-item-meta">Provisioned: {{website.domain}} ({{website.status}})</div>{{/if}}
    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}
  </div>
  {{else}}
  <div class="content-item-meta">No provisioned requests.</div>
  {{/each}}
</div>

<div data-tab-pane="rejected" style="display:none;">
  {{#each rejected.data}}
  <div class="content-item" style="margin-bottom:10px;">
    <div class="content-item-title">{{business_name}} · {{website_type}}</div>
    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; · status: {{status}}</div>
    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}
  </div>
  {{else}}
  <div class="content-item-meta">No rejected requests.</div>
  {{/each}}
</div>

<div data-tab-pane="all" style="display:none;">
  {{#each all.data}}
  <div class="content-item" style="margin-bottom:10px;">
    <div class="content-item-title">{{business_name}} · {{website_type}}</div>
    <div class="content-item-meta">{{contact_name}} &lt;{{contact_email}}&gt; · status: {{status}}</div>
    {{#if website.domain}}<div class="content-item-meta">Provisioned: {{website.domain}} ({{website.status}})</div>{{/if}}
    {{#if notes}}<div class="content-item-meta">Note: {{notes}}</div>{{/if}}
  </div>
  {{else}}
  <div class="content-item-meta">No requests yet.</div>
  {{/each}}
</div>
''',
  'websites': '''
<div class="ws-wrap" style="display:flex;flex-direction:column;height:100%;font-size:0.85rem;">
  <div class="ws-tabs" style="display:flex;gap:4px;padding:12px 16px 0;flex-wrap:wrap;">
    <button type="button" class="tab-button active" data-tab="sites">Websites</button>
    <button type="button" class="tab-button" data-tab="plans">Plans</button>
  </div>
  <div class="ws-body" style="flex:1;overflow-y:auto;padding:12px 16px;">

    <div data-tab-pane="sites">
      <div style="display:flex;gap:8px;margin-bottom:12px;align-items:center;flex-wrap:wrap;">
        <input data-set="wq" data-refresh placeholder="Search domain or title…" style="flex:1;min-width:160px;max-width:260px;padding:5px 9px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
        <select data-set="wstatus" data-refresh style="padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <option value="">All statuses</option>
          <option value="active">Active</option>
          <option value="inactive">Inactive</option>
          <option value="pending">Pending</option>
        </select>
        <span style="font-size:0.78rem;opacity:0.65;">{{sites.total}} site(s)</span>
      </div>

      <details class="ws-new" style="margin-bottom:14px;border:1px solid var(--border,rgba(128,128,128,0.25));border-radius:10px;padding:10px 14px;">
        <summary style="cursor:pointer;font-weight:600;font-size:0.88rem;">+ New website</summary>
        <form data-form style="display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:8px;margin-top:12px;">
          <input name="domain" required placeholder="domain.com" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <input name="title" required placeholder="Site title" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <select name="template" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
            {{#each templates.templates}}<option value="{{type}}">{{label}}</option>{{/each}}
          </select>
          <select name="user_schema" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
            <option value="single">Single user</option>
            <option value="team">Team</option>
            <option value="company">Company</option>
          </select>
          <select name="plan_id" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
            <option value="">No plan</option>
            {{#each plans.plans}}<option value="{{id}}">{{name}} — {{price_cents}}¢</option>{{/each}}
          </select>
          <input name="description" placeholder="Description (optional)" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <div style="grid-column:1/-1;"><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/admin/websites" data-collect data-confirm="Create this website?">Create website</button></div>
        </form>
      </details>

      {{#each sites.data}}
        <div class="ws-site" style="border:1px solid var(--border,rgba(128,128,128,0.2));border-radius:10px;padding:12px 14px;margin-bottom:10px;">
          <div style="display:flex;align-items:flex-start;justify-content:space-between;gap:10px;flex-wrap:wrap;">
            <div style="min-width:0;">
              <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
                <strong style="font-size:0.92rem;">{{title}}</strong>
                <span style="font-size:0.75rem;font-family:monospace;opacity:0.7;">{{domain}}</span>
                <span style="font-size:0.72rem;border-radius:999px;padding:1px 9px;{{#ifeq status active}}background:rgba(80,160,80,0.15);{{else}}background:rgba(160,120,40,0.15);{{/ifeq}}">{{status}}</span>
              </div>
              <div style="margin-top:4px;font-size:0.78rem;opacity:0.7;">
                {{user_schema}} schema{{#if plan.name}} · plan: {{plan.name}}{{/if}}{{#if owner.name}} · owner: {{owner.name}}{{/if}} · {{config_path}}
              </div>
            </div>
            <div style="display:flex;gap:6px;flex-shrink:0;flex-wrap:wrap;">
              <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/admin/websites/{{id}}/export" data-confirm="Queue a site export?">Export</button>
              {{#ifeq status active}}
                <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"inactive"}' data-post="/admin/websites/{{id}}" data-confirm="Deactivate this website?">Deactivate</button>
              {{else}}
                <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"status":"active"}' data-post="/admin/websites/{{id}}">Activate</button>
              {{/ifeq}}
            </div>
          </div>
        </div>
      {{else}}<p style="opacity:0.6;">No websites match.</p>{{/each}}
    </div>

    <div data-tab-pane="plans" style="display:none;">
      <details class="ws-newplan" style="margin-bottom:14px;border:1px solid var(--border,rgba(128,128,128,0.25));border-radius:10px;padding:10px 14px;">
        <summary style="cursor:pointer;font-weight:600;font-size:0.88rem;">+ New plan</summary>
        <form data-form style="display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:8px;margin-top:12px;">
          <input name="slug" required placeholder="slug" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <input name="name" required placeholder="Plan name" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <input name="price_cents" required type="number" min="0" placeholder="Price (cents)" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <input name="limits[websites]" required type="number" min="0" placeholder="Max websites" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <input name="limits[pages]" required type="number" min="0" placeholder="Max pages" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <input name="limits[storage_mb]" required type="number" min="0" placeholder="Storage MB" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <input name="sort_order" type="number" min="0" placeholder="Sort order" style="padding:6px 9px;font-size:0.82rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;">
          <div style="grid-column:1/-1;"><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-post="/admin/plans" data-collect data-confirm="Create this plan?">Create plan</button></div>
        </form>
      </details>

      {{#each plans.plans}}
        <div class="ws-plan" style="display:flex;align-items:center;gap:10px;padding:9px 0;border-bottom:1px solid rgba(128,128,128,0.15);flex-wrap:wrap;">
          <div style="flex:1;min-width:200px;">
            <strong style="font-size:0.88rem;">{{name}}</strong>
            <span style="font-size:0.75rem;font-family:monospace;opacity:0.65;margin-left:6px;">{{slug}}</span>
          </div>
          <span style="font-size:0.82rem;">{{price_cents}}¢</span>
          <span style="font-size:0.72rem;border-radius:999px;padding:1px 9px;{{#ifeq is_active true}}background:rgba(80,160,80,0.15);{{else}}background:rgba(160,120,40,0.15);{{/ifeq}}">{{#ifeq is_active true}}active{{else}}inactive{{/ifeq}}</span>
          <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm" data-method="PUT" data-body='{"is_active":{{#ifeq is_active true}}false{{else}}true{{/ifeq}}}' data-post="/admin/plans/{{id}}">{{#ifeq is_active true}}Deactivate{{else}}Activate{{/ifeq}}</button>
        </div>
      {{else}}<p style="opacity:0.6;">No plans defined — the public wizard has nothing to sell.</p>{{/each}}
    </div>

  </div>
</div>
''',  // Mini-template: one village stat card. Values update in place —  // Mini-template: one live network stat card — values update in place.
  'network_stat_card': '''
<div class="network-stat">
  <div class="network-stat-value">{{value}}</div>
  <div class="network-stat-label">{{label}}</div>
</div>
''',  // Office — pencraft submission/document create form. The kind
  // <select> carries data-doc-kind so the app can swap the body slot
  // ([data-doc-body]) between the rich editor and the media picker.
  // Editable per-node via storage/templates/office_doc_form.html.
  'office_doc_form': '''
<div>
  <label class="office-field">Title <input type="text" data-field="title"></label>
  <label class="office-field">Kind
    <select data-field="kind" data-doc-kind>
      {{#each kinds}}
      <option value="{{value}}">{{label}}</option>
      {{/each}}
    </select>
  </label>
  <label class="office-field">Tags <input type="text" data-field="tags"><span class="office-field-hint">Comma-separated — song, recipe, poem, series…</span></label>
  <label class="office-field">Assign to <input type="text" data-field="assigned_to"><span class="office-field-hint">Who should pick this up (optional)</span></label>
  <div data-doc-body></div>
</div>
''',
  // Office — pencraft document list row. Rendered per doc via
  // TemplateService.renderFragmentCached; status_color is computed
  // by the app (status → accent). Editable per-node via
  // storage/templates/office_doc_row.html.
  'office_doc_row': '''
<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}">
  <div class="office-row-title">{{title}}</div>
  <div class="office-row-meta">
    <span class="office-row-dot" style="background:{{status_color}}"></span>
    <span class="office-meta-kind">{{kind_label}}</span>
    <span class="office-meta-sep">·</span>
    <span class="office-meta-status" style="color:{{status_color}}">{{status_label}}</span>
  </div>
  {{#if tags}}<div class="office-row-tags">{{tags}}</div>{{/if}}
</button>
''',
  // Office — desk note list row (pinned marker + timestamp).
  'office_note_row': '''
<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}{{#if pinned}} office-row-pin{{/if}}" data-action="note-open" data-slug="{{slug}}">
  <div class="office-row-title office-row-title--ellipsis">{{pin}}{{label}}</div>
  <div class="office-row-time">{{updated}}</div>
</button>
''',
  // Office — task line (checkbox + label + due + list chip + delete).
  // Interactive children use data-action for BindService delegation.
  'office_task_row': '''
<div class="office-line-row{{#if done}} office-line-row--done{{/if}}">
  <input type="checkbox" data-action="task-toggle" data-slug="{{slug}}"{{#if done}} checked{{/if}}>
  <span class="office-line-label{{#if done}} office-line-label--done{{/if}}">{{text}}</span>
  {{#if due}}<span class="office-due{{#if due_overdue}} office-due--overdue{{else}}{{#if due_today}} office-due--today{{/if}}{{/if}}">{{due_label}}</span>{{/if}}
  {{#if list}}<span class="office-chip">{{list}}</span>{{/if}}
  <span class="office-row-actions"><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-btn-danger-ghost" data-action="task-del" data-slug="{{slug}}">✕</button></span>
</div>
''',
  // Office — generic pick-list row (meetings, events, shipments,
  // venues, projects): title + one subtitle line, click to open.
  'office_pick_row': '''
<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}">
  <div class="office-row-title office-row-title--ellipsis">{{title}}</div>
  <div class="office-row-sub">{{subtitle}}</div>
</button>
''',
  // Office — pick-list row for BindService-bound lists (meetings,
  // shipments, events, venues, projects): same chrome as
  // office_pick_row plus data-action/data-slug for delegated clicks.
  'office_pick_bind_row': '''
<button type="button" class="office-row-btn{{#if selected}} office-row-btn--active{{/if}}" data-action="{{action}}" data-slug="{{slug}}">
  <div class="office-row-title office-row-title--ellipsis">{{title}}</div>
  <div class="office-row-sub">{{subtitle}}</div>
</button>
''',
  // Office — shipment order row: status chip, label, stamps, action
  // buttons (data-order-action / data-order-del wired in Dart).
  'office_order_row': '''
<div class="office-line-row office-line-row--boxed">
  <span class="office-status-chip{{#ifeq status shipped}} office-status-chip--muted{{/ifeq}}">{{status}}</span>
  <span class="office-order-label{{#ifeq status shipped}} office-order-label--shipped{{/ifeq}}">{{label}}</span>
  {{#if packed_stamp}}<span class="office-stamp">packed by {{packed_by_name}}</span>{{/if}}
  {{#if shipped_stamp}}<span class="office-stamp">shipped by {{shipped_by_name}}</span>{{/if}}
  {{#each actions}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-action{{#if primary}} office-action--primary{{else}} office-action--ghost{{/if}}" data-order-action="{{to}}">{{label}}</button>{{/each}}
  {{#if can_delete}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-icon-danger" data-order-del title="Remove order">✕</button>{{/if}}
</div>
''',
  // Office — meeting time-slot poll row (data-slot-vote / data-slot-pick).
  'office_slot_row': '''
<div class="office-line-row office-line-row--boxed">
  <span class="office-slot-when">{{when}}</span>
  <span class="office-slot-counts">{{counts}}</span>
  {{#each votes}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-action{{#if active}} office-action--active{{else}} office-action--ghost{{/if}}" data-slot-vote="{{value}}">{{label}}</button>{{/each}}
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-action office-action--pick" data-slot-pick title="Schedule the meeting for this time">Pick</button>
</div>
''',
  // Office — ledger entry row (data-ledger-edit / data-ledger-del).
  'office_ledger_row': '''
<div class="office-line-row office-line-row--flat">
  <span class="office-ledger-date">{{date}}</span>
  <span class="office-ledger-kind">{{kind_label}}</span>
  {{#if flag}}<span class="office-ledger-flag">{{flag}}</span>{{/if}}
  <span class="office-ledger-desc">{{desc}}</span>
  {{#if note}}<span class="office-ledger-note">· {{note}}</span>{{/if}}
  {{#if amount}}<span class="office-ledger-amount{{#if neg}} office-ledger-amount--neg{{/if}}">{{amount}}</span>{{/if}}
  <span class="office-ledger-bal">bal {{balance}}</span>
  <span class="office-ledger-by">{{created_by}}</span>
  {{#if can_moderate}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-icon-ghost" data-ledger-edit data-slug="{{slug}}" title="Edit entry">✎</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-icon-danger" data-ledger-del data-slug="{{slug}}">✕</button>{{/if}}
</div>
''',
  // Office — subscriber list row (data-sub-edit / data-sub-del).
  'office_subscriber_row': '''
<div class="office-line-row office-line-row--flat">
  <div class="office-sub-main">
    <div class="office-sub-name{{#if lapsed}} office-sub-name--lapsed{{/if}}">{{name}}</div>
    <div class="office-sub-meta">{{meta}}</div>
  </div>
  {{#if can_moderate}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-icon-ghost" data-sub-edit data-slug="{{slug}}" title="Edit subscriber">✎</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-icon-danger" data-sub-del data-slug="{{slug}}">✕</button>{{/if}}
</div>
''',
  // Office — chat conversation list row.
  'office_conv_row': '''
<button type="button" class="office-conv-row{{#if active}} office-conv-row-active{{/if}}">
  <span class="office-conv-ava">{{{avatars}}}</span>
  <span class="office-conv-body">
    <span class="office-conv-top"><span class="office-conv-title">{{title}}</span><span class="office-conv-meta">{{#if time}}<span class="office-conv-time">{{time}}</span>{{/if}}{{#if unread}}<span class="office-conv-unread">{{unread}}</span>{{/if}}</span></span>
    {{#if preview}}<span class="office-conv-preview">{{preview}}</span>{{/if}}
  </span>
</button>
''',
  // Office — meeting create form (fields wired via data-field /
  // data-slot-rows / data-add-slot / data-submit in Dart).
  'office_meeting_form': '''
<div class="office-form">
  <h3 class="office-form-title">New meeting</h3>
  <input type="text" class="office-form-input" data-field="title" placeholder="Meeting title (e.g. Weekly sync)">
  <div class="office-form-label">Proposed times — members vote yes / maybe / no:</div>
  <div class="office-form-slots" data-slot-rows></div>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-form-slot-add" data-add-slot>+ Add a time</button>
  <div class="office-form-label">—or schedule for an exact time (no poll):</div>
  <input type="datetime-local" data-field="exact">
  <p class="office-form-hint">If an exact time is set it wins; otherwise the meeting opens as a poll over the proposed times.</p>
  <button type="button" class="tendrilmesh-btn office-btn-primary" data-submit>Create meeting</button>
</div>
''',
  // Office — one proposed-time row inside office_meeting_form.
  'office_slot_input_row': '''
<div class="office-form-slot-row"><input type="datetime-local"><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-icon-danger" data-slot-rm>✕</button></div>
''',
  // Office — event create form. Venue options, the "+ New venue" row
  // and the notes rich-editor are injected into the marked containers.
  'office_event_form': '''
<div class="office-form">
  <h3 class="office-form-title">New event</h3>
  <input type="text" data-field="title" placeholder="Title (e.g. Winter benefit concert)">
  <input type="date" data-field="date" placeholder="Date">
  <div class="office-form-time-row">
    <input type="time" data-field="start" placeholder="Start">
    <input type="time" data-field="end" placeholder="End">
  </div>
  <select data-field="venue"></select>
  <div data-venue-add></div>
  <input type="text" data-field="location" placeholder="Location detail (room, address…)">
  <input type="number" data-field="expected" placeholder="Expected income (\$ — fundraising events)">
  <div class="office-form-label" style="margin:0.4rem 0 0.35rem;">Notes</div>
  <div data-notes></div>
  <button type="button" class="tendrilmesh-btn office-btn-primary office-form-submit" data-submit>Create event</button>
</div>
''',
  // Office — shipment batch create form. Consumable rows and the
  // stock datalist are injected by Dart.
  'office_shipment_form': '''
<div class="office-form office-form--wide">
  <h3 class="office-form-title">New shipment batch</h3>
  <input type="text" class="office-form-input" data-field="title" placeholder="Title (e.g. Issue 12 mailing)">
  <div class="office-form-label">Orders — one per line (name + address, or whatever identifies the package):</div>
  <textarea class="office-form-orders" data-field="orders" placeholder="Jane D. — 12 Pine St&#10;Bob R. — 44 Oak Ave"></textarea>
  <label class="office-form-check"><input type="checkbox" data-field="include-subs"> <span>Also enroll all active subscribers as orders</span></label>
  <div class="office-form-label office-form-label--gap">Consumables used per package (packing auto-logs these to the ledger):</div>
  <div class="office-form-slots" data-cons-rows></div>
  <datalist id="ship-consumables" data-cons-datalist></datalist>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-form-add-gap" data-add-cons>+ Consumable</button>
  <button type="button" class="tendrilmesh-btn office-btn-primary office-form-submit" data-submit>Create shipment</button>
</div>
''',
  // Office — one consumable row inside office_shipment_form.
  'office_cons_row': '''
<div class="office-form-slot-row">
  <input type="text" class="office-form-cons-item" data-cons-item placeholder="Item" list="ship-consumables">
  <input type="number" step="any" min="0" class="office-form-cons-qty" data-cons-qty value="1">
  <input type="text" class="office-form-cons-unit" data-cons-unit placeholder="unit" value="count">
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-icon-danger" data-cons-rm>✕</button>
</div>
''',
  // Office — subscriber add/edit form. Status/term selects, the term
  // help button and action buttons are populated by Dart.
  'office_subscriber_form': '''
<div>
  <div class="office-form-title-sm" data-form-title>Add subscriber</div>
  <div class="office-field"><div class="office-field-label">Name</div><input type="text" data-field="name" placeholder="Full name *"></div>
  <div class="office-field"><div class="office-field-label">Email</div><input type="email" data-field="email" placeholder="Email (optional)"></div>
  <div class="office-field"><div class="office-field-label">Address</div><input type="text" data-field="addr1" placeholder="Street address"></div>
  <div class="office-field"><input type="text" data-field="addr2" placeholder="Apt / line 2"></div>
  <div class="office-field"><div class="office-field-label">City / State / Zip</div>
    <div class="office-form-addr-row">
      <input type="text" data-field="city" placeholder="City" class="office-sub-city">
      <input type="text" data-field="state" placeholder="ST" class="office-sub-state">
      <input type="text" data-field="zip" placeholder="Zip" class="office-sub-zip">
    </div>
  </div>
  <div class="office-field"><div class="office-field-label">Subscription</div><select data-field="status"></select></div>
  <div class="office-field"><div class="office-field-label">Member since</div><input type="date" data-field="since"></div>
  <div class="office-field"><div class="office-field-label office-field-label--row">Subscription term <span data-term-help></span></div><select data-field="term"></select></div>
  <div class="office-field"><div class="office-field-label">Sub ends (blank = ongoing)</div><input type="date" data-field="expires"></div>
  <div class="office-field office-field--last"><div class="office-field-label">Note</div><input type="text" data-field="note" placeholder="Note (optional)"></div>
  <div class="office-form-actions" data-actions></div>
</div>
''',
  // Office — ledger entry form. Kind/flag/subscriber selects and the
  // money vs inventory field groups are toggled by Dart.
  'office_ledger_form': '''
<div class="office-form-fields">
  <div class="office-form-title-sm" data-form-title>Record entry</div>
  <select data-field="kind"></select>
  <div data-money-wrap>
    <input type="number" min="0" step="0.01" placeholder="Amount (\$)" data-field="amount">
    <input type="text" placeholder="Category (e.g. subscriptions, printing)" data-field="category">
  </div>
  <select data-field="flag" style="display:none"></select>
  <select data-field="subscriber" style="display:none" title="Link this payment to a subscriber — updates their status"></select>
  <div data-inv-wrap style="display:none">
    <input type="text" placeholder="Item (e.g. Envelopes, Stamps)" data-field="item">
    <div class="office-form-addr-row">
      <input type="number" step="any" placeholder="Qty" data-field="qty" class="office-ledger-qty">
      <input type="text" placeholder="Unit (count, sheet…)" data-field="unit" class="office-ledger-unit">
    </div>
  </div>
  <input type="text" placeholder="Note (optional)" data-field="note">
  <input type="date" data-field="date">
  <div class="office-form-actions office-form-actions--tight" data-actions></div>
</div>
''',
  // Office — venue create/edit form. Amenity checkboxes, image upload
  // rows and submit are wired by Dart via data-* hooks.
  'office_venue_form': '''
<div class="office-form">
  <h3 class="office-form-title" data-form-title>New venue</h3>
  <input type="text" data-field="name" placeholder="Name (e.g. The Rusty Nail)">
  <input type="text" data-field="location" placeholder="Location / town">
  <input type="text" data-field="address" placeholder="Street address">
  <input type="text" data-field="contact_name" placeholder="Contact name">
  <input type="email" data-field="contact_email" placeholder="Contact email">
  <input type="text" data-field="contact_phone" placeholder="Contact phone">
  <input type="number" data-field="capacity" placeholder="Capacity">
  <div class="office-amen-row">
    <label class="office-amen"><input type="checkbox" data-amen="has_bar"> Bar</label>
    <label class="office-amen"><input type="checkbox" data-amen="has_kitchen"> Kitchen</label>
    <label class="office-amen"><input type="checkbox" data-amen="has_stage"> Stage</label>
    <label class="office-amen"><input type="checkbox" data-amen="has_pa"> PA / sound</label>
  </div>
  <input type="text" data-field="website" placeholder="Website">
  <textarea rows="3" data-field="social_media" placeholder="One URL per line"></textarea>
  <div class="office-img-row"><input type="text" data-field="floor_plan" placeholder="Floor plan image URL"><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-img-upload" data-upload-single="floor_plan">Upload</button></div>
  <div class="office-img-row"><input type="text" data-field="cover_image" placeholder="Cover image URL"><button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-img-upload" data-upload-single="cover_image">Upload</button></div>
  <textarea rows="3" data-field="interior_images" placeholder="One image URL per line"></textarea>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-btn-ghost office-form-add-gap" data-upload-interiors>Upload images</button>
  <input type="text" data-field="notes" placeholder="Notes">
  <input type="text" data-field="setup_notes" placeholder="Load-in / setup notes">
  <input type="text" data-field="accessibility_notes" placeholder="Accessibility notes">
  <button type="button" class="tendrilmesh-btn office-btn-primary office-form-submit" data-submit>Create venue</button>
</div>
''',
  // Office — project create form.
  'office_project_form': '''
<div class="office-form">
  <h3 class="office-form-title">New project</h3>
  <input type="text" data-field="title" placeholder="Title (e.g. Issue 12 coverage)">
  <div class="office-form-time-row">
    <input type="text" data-field="series" placeholder="Series (optional, e.g. Monthly issues)">
    <input type="date" data-field="due">
  </div>
  <div class="office-form-label" style="margin:0.4rem 0 0.35rem;">Notes</div>
  <div data-notes></div>
  <button type="button" class="tendrilmesh-btn office-btn-primary office-form-submit" data-submit>Create project</button>
</div>
''',
  // Office — one chat message column. Avatar is prepended by Dart;
  // typed content (attachment/poll) is injected into [data-msg-extra].
  'office_chat_msg': '''
<div class="office-chat-msg">
  <div class="office-chat-meta">
    <span class="office-chat-sender{{#if mine}} office-chat-sender--mine{{/if}}">{{sender}}</span>
    <span class="office-chat-time">{{time}}</span>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-chat-act" data-msg-reply title="Reply">↩</button>
    <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-chat-act" data-msg-react title="React">☺</button>
  </div>
  {{#if reply_quote}}<div class="office-chat-quote">{{reply_quote}}</div>{{/if}}
  <div data-msg-extra></div>
  {{#if body}}<div class="office-chat-bubble{{#if mine}} office-chat-bubble--mine{{/if}}">{{body}}</div>{{/if}}
  {{#if has_reactions}}<div class="office-chat-reactions">{{#each reactions}}<button type="button" class="office-chat-reaction{{#if mine_rx}} office-chat-reaction--mine{{/if}}" data-react-emoji="{{emoji}}" title="Toggle reaction">{{label}}</button>{{/each}}</div>{{/if}}
</div>
''',
  // Office — assembly (issue items) row. Drag attributes and the
  // move/remove/drag-drop wiring stay in Dart.
  'office_assembly_row': '''
<div class="office-assembly-row" data-sort-item="{{doc_slug}}">
  <span class="office-assembly-index">{{index}}</span>
  <span class="office-assembly-title">{{title}}</span>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-assembly-btn" data-asm-move="-1" title="Move up">↑</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-assembly-btn" data-asm-move="1" title="Move down">↓</button>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-assembly-btn office-assembly-btn--danger" data-asm-remove title="Remove from issue">✕</button>
</div>
''',
  // Office — chat poll card. Option vote wiring stays in Dart via
  // [data-poll-opt].
  'office_poll_card': '''
<div class="office-poll-card">
  <div class="office-poll-question">{{question}}</div>
  {{#each options}}<button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-poll-opt{{#if voted}} office-poll-opt--voted{{/if}}" data-poll-opt="{{id}}">{{label}}  ·  {{votes}}</button>{{/each}}
</div>
''',
  // Office — video-call room picker panel. Rooms list is filled into
  // [data-call-rooms] by Dart; room rows render from
  // office_call_room_row.
  'office_call_panel': '''
<div class="office-call-overlay">
  <div class="office-call-card">
    <h2 class="office-call-title">Video calls</h2>
    <p class="office-call-sub">Small-group calls run peer-to-peer between board members — nothing is recorded or routed through the server.</p>
    <div data-call-rooms></div>
    <div class="office-call-bar">
      <button type="button" class="tendrilmesh-btn office-btn-modal" data-call-new>Start a call</button>
      <button type="button" class="tendrilmesh-btn office-btn-modal office-muted" data-call-close>Close</button>
    </div>
  </div>
</div>
''',
  'office_call_room_row': '''
<div class="office-call-room-row">
  <span class="office-call-room-name">{{label}}</span>
  <button type="button" class="tendrilmesh-btn tendrilmesh-btn-sm office-btn-compact" data-call-join data-call-slug="{{slug}}">Join</button>
</div>
''',
  // Bulletin board — post card row for BindService-bound lists
  // (Workstream X.2). All display values are precomputed by the
  // widget's mapRow; action buttons render only when the server
  // flags allow and carry data-action for delegated clicks.
  'bulletin_post_row': '''
<div class="social-post bulletin-post{{#if dimmed}} bulletin-status-{{status}}{{/if}}">
  <div class="social-post-head">
    <a class="social-user-chip" href="/social/profile?id={{author_id}}"><span class="social-avatar">{{author_initial}}</span><span class="social-user-chip-text"><span class="social-user-chip-name">{{author_name}}</span></span></a>
    <span class="social-kind-badge">{{category_label}}</span>
    {{#if status_badge}}<span class="social-kind-badge">{{status_label}}</span>{{/if}}
    {{#if org_name}}<span class="social-degree">{{org_name}}</span>{{/if}}
    {{#if origin}}<span class="social-degree">via {{origin}}</span>{{/if}}
    {{#if location}}<span class="social-degree">{{location}}</span>{{/if}}
    <span class="social-post-when">{{when}}</span>
  </div>
  <p class="social-post-body">{{body}}</p>
  {{#if meta}}<p class="bulletin-meta">{{meta}}</p>{{/if}}
  {{#if has_actions}}<div class="social-post-actions">
    {{#if can_claim}}<button type="button" class="social-btn social-btn-small social-btn-primary" data-action="bulletin-claim" data-id="{{id}}">Claim</button>{{/if}}
    {{#if can_edit}}<button type="button" class="social-btn social-btn-small" data-action="bulletin-edit" data-id="{{id}}">Edit</button>
    <button type="button" class="social-btn social-btn-small social-btn-resolve" data-action="bulletin-resolve" data-id="{{id}}">Resolve</button>
    <button type="button" class="social-btn social-btn-small" data-action="bulletin-pause" data-id="{{id}}">Pause</button>{{/if}}
    {{#if can_moderate}}<button type="button" class="social-btn social-btn-small social-btn-danger" data-action="bulletin-remove" data-id="{{id}}">Remove</button>{{/if}}
    {{#if can_report}}<button type="button" class="social-btn social-btn-small" data-action="bulletin-report" data-id="{{id}}">Report</button>{{/if}}
  </div>{{/if}}
</div>
''',
  // Domicile member-space chrome (Workstream X.9 / P.4) — mirrors
  // tendrilmesh-node/storage/templates/domicile_*.html. The shell renders
  // once per sign-in; app links re-render the fragment per bind update.
  'domicile_gate': '''
<div class="domicile-gate" style="max-width:520px;margin:12vh auto;padding:0 1.5rem;text-align:center;font-family:system-ui,sans-serif;">
  <h1 style="font-size:1.6rem;margin-bottom:0.5rem;">{{site_name}}</h1>
  <p style="opacity:0.7;margin-bottom:1.5rem;">Member space — sign in to manage your account, notifications, and bookings.</p>
  <button type="button" class="tendrilmesh-btn" data-domicile-signin>Sign in</button>
</div>
''',
  'domicile_shell': '''
<div class="domicile-wrap" style="max-width:1200px;margin:0 auto;padding:2rem 1.5rem 4rem;font-family:system-ui,sans-serif;">
  <header style="display:flex;align-items:center;justify-content:space-between;gap:1rem;flex-wrap:wrap;margin-bottom:1.5rem;">
    <div><strong style="font-size:1.25rem;">Member space</strong><span style="opacity:0.6;font-size:0.9rem;"> {{site_name}}</span></div>
    <nav style="display:flex;gap:1rem;font-size:0.9rem;flex-wrap:wrap;">
      <a href="/" style="color:inherit;text-decoration:none;opacity:0.85;">Home</a>
      {{#if village}}<a href="/village" style="color:inherit;text-decoration:none;opacity:0.85;">Village</a>{{/if}}
      {{#if social}}<a href="/social" style="color:inherit;text-decoration:none;opacity:0.85;">Social</a>{{/if}}
    </nav>
  </header>
  <p style="font-size:0.95rem;opacity:0.8;margin:0 0 0.5rem;">Signed in as {{user_name}}.</p>
  <div class="domicile-apps" style="display:flex;gap:1.25rem;font-size:0.9rem;margin-bottom:2rem;flex-wrap:wrap;">
    <span data-bind="apps" hidden></span><span data-domicile-apps-out></span>
  </div>
  <div data-domicile-views></div>
  <div style="margin-top:2.5rem;text-align:center;">
    <button type="button" class="tendrilmesh-btn" data-domicile-signout>Sign out</button>
  </div>
</div>
''',
  'domicile_app_links': '''
{{#each links}}<a class="domicile-app-link" href="{{href}}" style="color:inherit;text-decoration:none;border-bottom:1px solid rgba(128,128,128,0.4);padding-bottom:1px;">{{label}}</a>{{/each}}{{#if show_empty}}<span style="opacity:0.6;">No workspaces available.</span>{{/if}}
''',
};
