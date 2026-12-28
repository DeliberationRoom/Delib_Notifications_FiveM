(function () {
    'use strict';

    var TYPE_META = {
        info: { color: '#54a4ff', glyph: 'i' },
        success: { color: '#60d08c', glyph: '\u2713' },
        warning: { color: '#f0ba50', glyph: '!' },
        error: { color: '#ec5e5e', glyph: '\u2715' }
    };

    var ICONS = {
        ped__uncuff: '<svg viewBox="0 0 24 24"><rect x="4" y="10" width="7" height="8" rx="1.5"/><rect x="13" y="10" width="7" height="8" rx="1.5"/><path d="M7.5 10V8a2.5 2.5 0 0 1 5 0"/><path d="M16.5 10V8a2.5 2.5 0 0 0-4.2-1.8"/></svg>',
        ped__arrest: '<svg viewBox="0 0 24 24"><rect x="4" y="10" width="7" height="8" rx="1.5"/><rect x="13" y="10" width="7" height="8" rx="1.5"/><path d="M7.5 10V7.5a2.5 2.5 0 0 1 5 0V10"/><path d="M16.5 10V7.5a2.5 2.5 0 0 0-5 0"/></svg>',
        self__k9: '<svg viewBox="0 0 24 24"><path d="M4 14c1.5-4 4-6 8-6 2.2 0 3.4.8 4.5 2L20 8l-1 4 1.5 2.5H18l-1 3H8l-1.5-2.5H4z"/><circle cx="9" cy="12" r="0.8" fill="currentColor" stroke="none"/><path d="M14 16.5c.4 1.4-.2 2.5-1.5 3"/></svg>',
        self__bodycam_start_recording: '<svg viewBox="0 0 24 24"><rect x="3" y="8" width="13" height="9" rx="1.5"/><path d="M16 11l5-2.5v8L16 14z"/><circle cx="8" cy="12.5" r="1.4" fill="currentColor" stroke="none"/></svg>',
        ped__request_backup: '<svg viewBox="0 0 24 24"><path d="M12 3l8 4v5c0 5-3.4 8.4-8 9-4.6-.6-8-4-8-9V7z"/><path d="M12 8v5"/><path d="M12 16h.01"/></svg>',
        backup__pursuit: '<svg viewBox="0 0 24 24"><path d="M4 16h11l3-5h2v5h-2"/><circle cx="7.5" cy="17.5" r="1.6"/><circle cx="16.5" cy="17.5" r="1.6"/><path d="M4 13h6l2-4h4"/></svg>',
        backup__spike_strips: '<svg viewBox="0 0 24 24"><path d="M3 16h18"/><path d="M5 16l2-7 2 7 2-7 2 7 2-7 2 7 2-7 2 7"/></svg>',
        ped__set_scene_perimeter: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/><path d="M12 4v2M12 18v2M4 12h2M18 12h2"/></svg>',
        trunk__field_test: '<svg viewBox="0 0 24 24"><path d="M9 3h6"/><path d="M10 3v6l-4.5 8.2A2 2 0 0 0 7.3 20h9.4a2 2 0 0 0 1.8-2.8L14 9V3"/><path d="M8.2 14h7.6"/></svg>',
        trunk__evidence_inventory: '<svg viewBox="0 0 24 24"><rect x="4" y="7" width="16" height="13" rx="1.5"/><path d="M8 7V5.5A1.5 1.5 0 0 1 9.5 4h5A1.5 1.5 0 0 1 16 5.5V7"/><path d="M4 12h16"/></svg>',
        ped__hand_citation: '<svg viewBox="0 0 24 24"><path d="M7 3h8l4 4v14H7z"/><path d="M15 3v4h4"/><path d="M10 12h6M10 16h4"/></svg>',
        ped__hand_warning: '<svg viewBox="0 0 24 24"><path d="M12 4l9 16H3z"/><path d="M12 10v4"/><path d="M12 17h.01"/></svg>',
        ped__hand_report: '<svg viewBox="0 0 24 24"><path d="M7 3h8l4 4v14H7z"/><path d="M15 3v4h4"/><path d="M10 11h6M10 14h6M10 17h3"/></svg>',
        ped__check_id: '<svg viewBox="0 0 24 24"><rect x="3" y="6" width="18" height="12" rx="1.5"/><circle cx="9" cy="12" r="2"/><path d="M13 10.5h5M13 13.5h4"/></svg>',
        ped__medical_check: '<svg viewBox="0 0 24 24"><path d="M12 20s-7-4.4-7-9.2A3.8 3.8 0 0 1 12 8a3.8 3.8 0 0 1 7 2.8C19 15.6 12 20 12 20z"/><path d="M8 12h2l1-2 2 4 1-2h2"/></svg>',
        ped__search: '<svg viewBox="0 0 24 24"><circle cx="11" cy="11" r="6"/><path d="M16 16l4.5 4.5"/></svg>',
        traffic_stop__allow_to_leave: '<svg viewBox="0 0 24 24"><path d="M4 12h12"/><path d="M12 7l5 5-5 5"/><path d="M20 5v14"/></svg>',
        ped__return_to_vehicle: '<svg viewBox="0 0 24 24"><path d="M4 15h11l3-5h2v5"/><circle cx="7.5" cy="16.5" r="1.5"/><circle cx="16" cy="16.5" r="1.5"/><path d="M8 8h5l-2 3"/></svg>',
        traffic_stop__vehicle: '<svg viewBox="0 0 24 24"><path d="M4 15h16l-1.5-5.5A2 2 0 0 0 16.6 8H7.4a2 2 0 0 0-1.9 1.5z"/><circle cx="7.5" cy="16.5" r="1.5"/><circle cx="16.5" cy="16.5" r="1.5"/><path d="M3 15h18"/></svg>',
        ped__talk: '<svg viewBox="0 0 24 24"><path d="M5 6h14v9H9l-4 3z"/></svg>',
        backup__tow: '<svg viewBox="0 0 24 24"><path d="M3 16h10V9h4l3 4v3h1"/><circle cx="7" cy="17.5" r="1.5"/><circle cx="17" cy="17.5" r="1.5"/><path d="M13 9V6h3"/></svg>'
    };

    var stackEl = document.getElementById('stack');
    var historyEl = document.getElementById('history');
    var historyListEl = document.getElementById('history-list');
    var historyCloseEl = document.getElementById('history-close');
    var historyClearEl = document.getElementById('history-clear');

    var state = {
        position: 'TopCenter',
        scale: 1,
        toasts: {},
        order: [],
        historyOpen: false
    };

    var inGame = typeof GetParentResourceName === 'function';
    var previewHistory = [];

    function resourceName() {
        try {
            if (inGame) {
                return GetParentResourceName();
            }
        } catch (err) {}
        return 'DELIB_Notifications';
    }

    function post(name, payload) {
        if (!inGame || typeof fetch !== 'function') {
            return;
        }
        fetch('https://' + resourceName() + '/' + name, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(payload || {})
        }).catch(function () {});
    }

    function closeHistoryUi() {
        if (inGame) {
            post('closeHistory', {});
            return;
        }
        setHistoryOpen(false, []);
    }

    function clearHistoryUi() {
        if (inGame) {
            post('clearHistory', {});
            return;
        }
        previewHistory = [];
        renderHistory(previewHistory);
    }

    function typeMeta(kind) {
        return TYPE_META[kind] || TYPE_META.info;
    }

    function iconMarkup(toast) {
        if (toast.icon && ICONS[toast.icon]) {
            return ICONS[toast.icon];
        }
        return '<span class="toast-glyph">' + typeMeta(toast.type).glyph + '</span>';
    }

    function applyLayout(position, scale) {
        state.position = position || 'TopCenter';
        state.scale = Number(scale) || 1;
        stackEl.className = 'stack pos-' + state.position;
        document.documentElement.style.setProperty('--scale', String(state.scale));
    }

    function remainingFraction(toast, now) {
        var elapsed = now - toast.startedAt;
        if (toast.durationMs <= 0) {
            return 0;
        }
        return Math.max(0, Math.min(1, 1 - elapsed / toast.durationMs));
    }

    function renderToast(toast) {
        var meta = typeMeta(toast.type);
        var el = document.createElement('article');
        el.className = 'toast enter-' + state.position;
        el.dataset.id = String(toast.id);
        el.style.setProperty('--accent', meta.color);
        el.innerHTML =
            '<div class="toast-accent"></div>' +
            '<div class="toast-body">' +
                '<div class="toast-badge">' + iconMarkup(toast) + '</div>' +
                '<div class="toast-copy">' +
                    '<div class="toast-title"></div>' +
                    '<div class="toast-message"></div>' +
                '</div>' +
            '</div>' +
            '<div class="toast-bar"><div class="toast-bar-fill"></div></div>';
        el.querySelector('.toast-title').textContent = toast.title || '';
        el.querySelector('.toast-message').textContent = toast.message || '';
        el.querySelector('.toast-badge').style.background = meta.color + '38';
        toast.el = el;
        toast.fillEl = el.querySelector('.toast-bar-fill');
        return el;
    }

    function placeToast(toast) {
        if (!toast.el) {
            return;
        }
        if (stackEl.firstChild) {
            stackEl.insertBefore(toast.el, stackEl.firstChild);
        } else {
            stackEl.appendChild(toast.el);
        }
    }

    function removeToast(id, immediate) {
        var toast = state.toasts[id];
        if (!toast) {
            return;
        }
        var el = toast.el;
        delete state.toasts[id];
        state.order = state.order.filter(function (item) { return item !== id; });
        if (!el) {
            return;
        }
        if (immediate) {
            if (el.parentNode) {
                el.parentNode.removeChild(el);
            }
            return;
        }
        el.classList.add('leaving');
        setTimeout(function () {
            if (el.parentNode) {
                el.parentNode.removeChild(el);
            }
        }, 300);
    }

    function upsertToast(payload) {
        var id = payload.id;
        var now = Date.now();
        var existing = state.toasts[id];
        if (existing) {
            existing.startedAt = now;
            existing.durationMs = payload.durationMs;
            existing.title = payload.title;
            existing.message = payload.message;
            existing.type = payload.type;
            existing.icon = payload.icon;
            existing.el.classList.remove('leaving');
            existing.el.querySelector('.toast-title').textContent = payload.title || '';
            existing.el.querySelector('.toast-message').textContent = payload.message || '';
            placeToast(existing);
            return;
        }

        var toast = {
            id: id,
            title: payload.title || '',
            message: payload.message || '',
            type: payload.type || 'info',
            icon: payload.icon || null,
            durationMs: payload.durationMs || 4000,
            startedAt: now
        };
        state.toasts[id] = toast;
        state.order.push(id);
        renderToast(toast);
        placeToast(toast);
    }

    function clearToasts() {
        Object.keys(state.toasts).forEach(function (id) {
            removeToast(Number(id), true);
        });
        stackEl.innerHTML = '';
        state.toasts = {};
        state.order = [];
    }

    function formatTime(timestamp) {
        var date = new Date(Number(timestamp) || Date.now());
        if (isNaN(date.getTime())) {
            date = new Date();
        }
        var hh = String(date.getHours()).padStart(2, '0');
        var mm = String(date.getMinutes()).padStart(2, '0');
        var ss = String(date.getSeconds()).padStart(2, '0');
        return hh + ':' + mm + ':' + ss;
    }

    function renderHistory(items) {
        historyListEl.innerHTML = '';
        if (!items || !items.length) {
            var empty = document.createElement('div');
            empty.className = 'history-empty';
            empty.textContent = 'No notifications yet.';
            historyListEl.appendChild(empty);
            return;
        }
        items.forEach(function (item) {
            var meta = typeMeta(item.type);
            var row = document.createElement('div');
            row.className = 'history-item';
            row.style.setProperty('--accent', meta.color);
            row.innerHTML =
                '<div class="toast-badge">' + iconMarkup(item) + '</div>' +
                '<div class="toast-copy">' +
                    '<div class="history-meta">' +
                        '<span class="history-type"></span>' +
                        '<span class="history-time"></span>' +
                    '</div>' +
                    '<div class="history-title"></div>' +
                    '<div class="history-message"></div>' +
                '</div>';
            row.querySelector('.history-type').textContent = item.type || 'info';
            row.querySelector('.history-type').style.color = meta.color;
            row.querySelector('.history-time').textContent = formatTime(item.timestamp);
            row.querySelector('.history-title').textContent = item.title || '';
            row.querySelector('.history-message').textContent = item.message || '';
            historyListEl.appendChild(row);
        });
    }

    function setHistoryOpen(open, items) {
        state.historyOpen = !!open;
        historyEl.classList.toggle('hidden', !state.historyOpen);
        historyEl.setAttribute('aria-hidden', state.historyOpen ? 'false' : 'true');
        if (state.historyOpen) {
            renderHistory(items || []);
        }
    }

    function tick() {
        var now = Date.now();
        state.order.slice().forEach(function (id) {
            var toast = state.toasts[id];
            if (!toast) {
                return;
            }
            var frac = remainingFraction(toast, now);
            if (toast.fillEl) {
                toast.fillEl.style.width = (frac * 100).toFixed(2) + '%';
            }
            var remaining = toast.durationMs - (now - toast.startedAt);
            if (remaining <= 300 && remaining > 0 && toast.el) {
                toast.el.style.opacity = String(Math.max(0, remaining / 300));
            }
            if (remaining <= 0) {
                removeToast(id, false);
            }
        });
        requestAnimationFrame(tick);
    }

    window.addEventListener('message', function (event) {
        var data = event.data || {};
        if (data.action === 'config') {
            applyLayout(data.position, data.scale);
        } else if (data.action === 'notify') {
            upsertToast(data.toast || {});
        } else if (data.action === 'remove') {
            removeToast(data.id, false);
        } else if (data.action === 'clear') {
            clearToasts();
        } else if (data.action === 'history') {
            setHistoryOpen(data.open, data.items);
        } else if (data.action === 'paused') {
            document.body.classList.toggle('paused', !!data.value);
        }
    });

    historyCloseEl.addEventListener('click', function () {
        closeHistoryUi();
    });

    historyClearEl.addEventListener('click', function () {
        clearHistoryUi();
    });

    window.addEventListener('keydown', function (event) {
        if (!state.historyOpen) {
            return;
        }
        if (event.key === 'Escape' || event.key === 'u' || event.key === 'U') {
            event.preventDefault();
            closeHistoryUi();
        }
    });

    applyLayout('TopCenter', 1);
    requestAnimationFrame(tick);

    if (!inGame) {
        document.body.style.background = '#12161d';
        applyLayout('TopCenter', 1);
        upsertToast({ id: 1, title: 'Traffic Stop', message: 'Driver license and registration requested.', type: 'info', durationMs: 20000, icon: 'ped__check_id' });
        upsertToast({ id: 2, title: 'Custody', message: 'Suspect cuffed and detained.', type: 'success', durationMs: 20000, icon: 'ped__arrest' });
        upsertToast({ id: 3, title: 'Dispatch', message: 'Backup requested. Officer down panic.', type: 'warning', durationMs: 20000, icon: 'ped__request_backup' });
        upsertToast({ id: 4, title: 'Radar', message: 'LIDAR speed 82 mph.', type: 'error', durationMs: 20000, icon: 'traffic_stop__vehicle' });

        previewHistory = [
            { timestamp: Date.now(), type: 'error', title: 'Radar', message: 'LIDAR speed 82 mph.', icon: 'traffic_stop__vehicle' },
            { timestamp: Date.now() - 4000, type: 'warning', title: 'Dispatch', message: 'Backup requested. Officer down panic.', icon: 'ped__request_backup' },
            { timestamp: Date.now() - 8000, type: 'success', title: 'Custody', message: 'Suspect cuffed and detained.', icon: 'ped__arrest' },
            { timestamp: Date.now() - 12000, type: 'info', title: 'Traffic Stop', message: 'Driver license and registration requested.', icon: 'ped__check_id' }
        ];

        window.addEventListener('keydown', function (event) {
            if (event.defaultPrevented) {
                return;
            }
            if ((event.key === 'u' || event.key === 'U') && !state.historyOpen) {
                setHistoryOpen(true, previewHistory);
            }
        });
    }
})();
