import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

HTMLDivElement initializeReputationTrustRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '1000px';
  final String h = config['height'] != null ? '${config['height']}px' : '650px';

  final service = ReputationTrustService();
  service.initialize();

  final notify = locator.get<NotificationService>();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card reputation-trust $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  final header = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-header';
  header.append(document.createElement('span') as HTMLSpanElement
    ..innerText = '🤝 REPUTATION & TRUST');
  card.appendChild(header);

  final tabBar = document.createElement('div') as HTMLDivElement
    ..className = 'tab-container';
  card.appendChild(tabBar);

  final pane = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-content';
  pane.style.flex = '1';
  pane.style.overflowY = 'auto';
  pane.style.padding = '16px';
  card.appendChild(pane);

  void loading() => pane.textContent = 'Loading…';
  void fail(Object e) {
    pane.textContent = 'Failed to load.';
    notify.announce('Reputation error: $e');
  }

  // ----- My Reputation -----
  void renderReputation() {
    final userId = service.currentUserId;
    if (userId == null) {
      pane.textContent = 'Not signed in.';
      return;
    }
    loading();
    service.getReputation(userId).then((rep) {
      pane.textContent = '';

      final score = rep['reputation_score'];
      final tier = rep['access_level']?.toString() ?? 'unknown';

      final scoreBox = document.createElement('div') as HTMLDivElement;
      scoreBox.style.display = 'flex';
      scoreBox.style.gap = '16px';
      scoreBox.style.marginBottom = '16px';
      scoreBox.append(_statCard('Reputation', '${score ?? 0}'));
      scoreBox.append(_statCard('Access Tier', tier));
      scoreBox.append(_statCard(
          'P2P Access', (rep['can_access_p2p'] == true) ? 'Yes' : 'No'));
      scoreBox.append(_statCard(
          'Activity', rep['activity_status']?.toString() ?? '—'));
      pane.append(scoreBox);

      // Stats table
      final stats = rep['stats'];
      if (stats is Map) {
        final tbl = document.createElement('table') as HTMLTableElement
          ..className = 'data-table';
        stats.forEach((k, v) {
          final tr = document.createElement('tr') as HTMLTableRowElement;
          final tdK = document.createElement('td') as HTMLTableCellElement
            ..textContent = k.toString().replaceAll('_', ' ');
          final tdV = document.createElement('td') as HTMLTableCellElement
            ..textContent = '${v ?? 0}';
          tr.append(tdK);
          tr.append(tdV);
          tbl.append(tr);
        });
        pane.append(tbl);
      }

      // Token generation
      final tokenBtn = document.createElement('button') as HTMLButtonElement
        ..className = 'btn-primary'
        ..textContent = 'Generate reputation token'
        ..style.marginTop = '12px';
      tokenBtn.addEventListener(
          'click',
          ((Event e) {
            service.generateToken().then((res) {
              final token = res['token']?.toString() ?? '';
              window.prompt('Reputation token (share with a peer to establish trust):',
                  token);
              notify.announce('Reputation token generated.');
            }).catchError((err) {
              notify.announce('Token generation failed: $err');
            });
          }).toJS);
      pane.append(tokenBtn);

      // History
      final histHeader = document.createElement('h4') as HTMLHeadingElement
        ..textContent = 'Recent history'
        ..style.marginTop = '20px';
      pane.append(histHeader);

      final histContainer = document.createElement('div') as HTMLDivElement
        ..textContent = 'Loading history…';
      pane.append(histContainer);

      service.getHistory(userId).then((rows) {
        histContainer.textContent = '';
        if (rows.isEmpty) {
          histContainer.textContent = 'No history yet.';
          return;
        }
        final tbl = document.createElement('table') as HTMLTableElement
          ..className = 'data-table';
        final head = document.createElement('tr') as HTMLTableRowElement;
        for (final label in const ['When', 'Change', 'Reason', 'New score']) {
          final th = document.createElement('th') as HTMLTableCellElement
            ..textContent = label;
          head.append(th);
        }
        tbl.append(head);
        for (final row in rows) {
          final tr = document.createElement('tr') as HTMLTableRowElement;
          for (final val in [
            row['created_at']?.toString() ?? '',
            '${row['score_change'] ?? row['delta'] ?? ''}',
            row['reason']?.toString() ?? '',
            '${row['new_score'] ?? ''}',
          ]) {
            final td = document.createElement('td') as HTMLTableCellElement
              ..textContent = val;
            tr.append(td);
          }
          tbl.append(tr);
        }
        histContainer.append(tbl);
      }).catchError((err) {
        histContainer.textContent = 'Could not load history.';
      });
    }).catchError((e) {
      fail(e);
    });
  }

  // ----- Trust relationships -----
  void renderRelationships() {
    loading();
    final me = service.currentUserId;
    service.getRelationships().then((rels) {
      pane.textContent = '';
      if (rels.isEmpty) {
        pane.textContent = 'No trust relationships yet.';
        return;
      }
      final tbl = document.createElement('table') as HTMLTableElement
        ..className = 'data-table';
      final head = document.createElement('tr') as HTMLTableRowElement;
      for (final label in const ['Peer', 'Trust level', 'Established', '']) {
        final th = document.createElement('th') as HTMLTableCellElement
          ..textContent = label;
        head.append(th);
      }
      tbl.append(head);

      for (final rel in rels) {
        final peer1 = rel['peer1'];
        final peer2 = rel['peer2'];
        // Show the "other" peer relative to the current user.
        Map otherPeer;
        if (peer1 is Map && peer1['id'] == me) {
          otherPeer = peer2 is Map ? peer2 : {};
        } else {
          otherPeer = peer1 is Map ? peer1 : {};
        }

        final tr = document.createElement('tr') as HTMLTableRowElement;
        final tdPeer = document.createElement('td') as HTMLTableCellElement
          ..textContent = otherPeer['name']?.toString() ??
              'User #${otherPeer['id'] ?? '?'}';
        final tdLevel = document.createElement('td') as HTMLTableCellElement
          ..textContent = '${rel['trust_level'] ?? '—'}';
        final tdEst = document.createElement('td') as HTMLTableCellElement
          ..textContent = rel['established_at']?.toString() ?? '';
        final tdAction = document.createElement('td') as HTMLTableCellElement;

        final revokeBtn = document.createElement('button') as HTMLButtonElement
          ..className = 'btn-danger btn-small'
          ..textContent = 'Revoke';
        revokeBtn.addEventListener(
            'click',
            ((Event e) {
              final id = rel['id'];
              final relId = id is int ? id : int.tryParse('$id');
              if (relId == null) return;
              if (!window.confirm('Revoke this trust relationship?')) return;
              service.revokeTrust(relId).then((_) {
                notify.announce('Trust relationship revoked.');
                renderRelationships();
              }).catchError((err) {
                notify.announce('Revoke failed: $err');
              });
            }).toJS);
        tdAction.append(revokeBtn);

        tr.append(tdPeer);
        tr.append(tdLevel);
        tr.append(tdEst);
        tr.append(tdAction);
        tbl.append(tr);
      }
      pane.append(tbl);
    }).catchError((e) {
      fail(e);
    });
  }

  // ----- Establish trust -----
  void renderEstablish() {
    pane.textContent = '';

    final form = document.createElement('div') as HTMLDivElement;
    form.style.maxWidth = '520px';
    form.style.display = 'flex';
    form.style.flexDirection = 'column';
    form.style.gap = '10px';

    final intro = document.createElement('p') as HTMLParagraphElement
      ..textContent =
          'Enter a peer\'s user ID and the reputation token they shared with you. '
              'Both parties must have a reputation of at least 10.0.';
    form.append(intro);

    final peerIdInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..type = 'number'
      ..placeholder = 'Peer user ID';
    final tokenInput = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'form-input'
      ..placeholder = 'Peer reputation token';

    final submitBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = 'Establish trust';
    submitBtn.addEventListener(
        'click',
        ((Event e) {
          final peerId = int.tryParse(peerIdInput.value.trim());
          final token = tokenInput.value.trim();
          if (peerId == null || token.isEmpty) {
            notify.announce('Peer ID and reputation token are required.');
            return;
          }
          service.establishTrust(peerId, token).then((res) {
            notify.announce('Trust relationship established.');
            peerIdInput.value = '';
            tokenInput.value = '';
          }).catchError((err) {
            notify.announce('Establish failed: $err');
          });
        }).toJS);

    form.append(_labeled('Peer user ID', peerIdInput));
    form.append(_labeled('Peer reputation token', tokenInput));
    form.append(submitBtn);
    pane.append(form);
  }

  // ----- Mesh trust (node-level automatic relationships) -----
  void renderMeshTrust() {
    loading();
    service.getMeshNodes().then((res) {
      pane.textContent = '';
      final nodes = res['nodes'];
      if (nodes is! List) {
        pane.textContent = 'No mesh data.';
        return;
      }

      final all = nodes
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();

      bool isTrusted(Map<String, dynamic> n) {
        // Node rows carry trust_level; control rows carry control_trust
        // (the reciprocated relationship) plus reported trusted_peers.
        if (((n['trust_level'] as num?)?.toDouble() ?? 0) > 0) return true;
        return n['control_trust'] != null;
      }

      final trustedCount = all.where(isTrusted).length;

      final intro = document.createElement('p') as HTMLParagraphElement
        ..className = 'content-item-meta'
        ..textContent = all.isEmpty
            ? 'No mesh peers known yet.'
            : '$trustedCount of ${all.length} peer(s) trusted. Trust is '
                'automatic once a peer\'s reputation estimation exceeds '
                '5.0; the control plane is trusted by default. Use the '
                'toggle to manually trust or revoke a peer.';
      pane.append(intro);

      if (all.isEmpty) return;

      final tbl = document.createElement('table') as HTMLTableElement
        ..className = 'data-table';
      final head = document.createElement('tr') as HTMLTableRowElement;
      for (final label in const [
        'Peer',
        'Address',
        'Estimation',
        'Trust',
        'Source',
        'Trusted peers',
        'Status',
        '',
      ]) {
        final th = document.createElement('th') as HTMLTableCellElement
          ..textContent = label;
        head.append(th);
      }
      tbl.append(head);

      for (final n in all) {
        final tr = document.createElement('tr') as HTMLTableRowElement;
        final trust = (n['trust_level'] as num?)?.toDouble() ?? 0;
        final controlTrust = n['control_trust'];
        final ctLevel = controlTrust is Map
            ? ((controlTrust['level'] as num?)?.toDouble() ?? 0)
            : 0.0;
        final reported = n['trusted_peers'];
        final reportedCount = reported is List ? reported.length : 0;
        final trusted = isTrusted(n);
        final trustLabel = trusted
            ? (trust > 0
                ? trust.toStringAsFixed(
                    trust == trust.roundToDouble() ? 0 : 1)
                : ctLevel.toStringAsFixed(
                    ctLevel == ctLevel.roundToDouble() ? 0 : 1))
            : '—';
        for (final c in [
          n['display_name']?.toString() ?? '—',
          '${n['address'] ?? '?'}:${n['port'] ?? '?'}',
          '${n['reputation_score'] ?? 0}',
          trustLabel,
          n['trust_source']?.toString() ??
              (controlTrust != null ? 'control' : '—'),
          '$reportedCount',
          n['status']?.toString() ?? '—',
        ]) {
          final td = document.createElement('td') as HTMLTableCellElement
            ..textContent = c;
          tr.append(td);
        }
        final actionTd = document.createElement('td') as HTMLTableCellElement;
        final toggle = document.createElement('button') as HTMLButtonElement
          ..className = 'tab-button'
          ..textContent = trusted ? 'Revoke' : 'Trust';
        toggle.addEventListener(
            'click',
            ((Event e) {
              toggle.disabled = true;
              service.setMeshTrust(n, !trusted).then((ok) {
                toggle.disabled = false;
                if (ok) {
                  renderMeshTrust();
                } else {
                  window.alert('Trust update failed.');
                }
              });
            }).toJS);
        actionTd.append(toggle);
        tr.append(actionTd);
        tbl.append(tr);
      }
      pane.append(tbl);
    }).catchError((e) {
      fail(e);
    });
  }

  // ----- Tab wiring -----
  final tabs = <String, void Function()>{
    'My Reputation': renderReputation,
    'Trust Relationships': renderRelationships,
    'Mesh Trust': renderMeshTrust,
    'Establish Trust': renderEstablish,
  };

  final tabButtons = <HTMLButtonElement>[];
  String activeTab = 'My Reputation';
  tabs.forEach((label, renderFn) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'tab-button'
      ..textContent = label;
    btn.addEventListener(
        'click',
        ((Event e) {
          for (final b in tabButtons) {
            b.className = 'tab-button';
          }
          btn.className = 'tab-button active';
          activeTab = label;
          renderFn();
        }).toJS);
    tabButtons.add(btn);
    tabBar.append(btn);
  });

  tabButtons.first.className = 'tab-button active';
  renderReputation();

  autoRefreshWidget(card, 'reputation_trust', const Duration(seconds: 45),
      () async => tabs[activeTab]?.call(),
      livePrefixes: const {'/api/reputation', '/api/trust'});

  return card;
}

HTMLDivElement _statCard(String label, String value) {
  final box = document.createElement('div') as HTMLDivElement
    ..className = 'content-item';
  box.style.flex = '1';
  box.style.textAlign = 'center';
  final v = document.createElement('div') as HTMLDivElement
    ..textContent = value
    ..style.fontSize = '1.6rem'
    ..style.fontWeight = 'bold';
  final l = document.createElement('div') as HTMLDivElement
    ..className = 'content-item-meta'
    ..textContent = label;
  box.append(v);
  box.append(l);
  return box;
}

HTMLDivElement _labeled(String label, HTMLElement control) {
  final group = document.createElement('div') as HTMLDivElement;
  group.style.display = 'flex';
  group.style.flexDirection = 'column';
  group.style.gap = '4px';
  final lbl = document.createElement('label') as HTMLLabelElement
    ..textContent = label
    ..style.fontSize = '0.8rem';
  control.style.width = '100%';
  group.append(lbl);
  group.append(control);
  return group;
}
