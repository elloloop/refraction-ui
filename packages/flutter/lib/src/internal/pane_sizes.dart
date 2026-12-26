import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../components/resizable_pane_options.dart';

/// What one panel starts with and how far it goes.
typedef PaneRule = ({
  RefractionPaneSize size,
  RefractionPaneSize min,
  RefractionPaneSize? max,
  bool collapsible,
  RefractionPaneSize rail,
});

/// What each of [count] panels starts with: its own entry of [panes] goes before
/// the lists of percentages.
///
/// Sizes that are not one for each panel say nothing about any of them.
List<PaneRule> paneRules(
  int count, {
  List<RefractionResizablePaneOptions>? panes,
  List<double>? defaultSizes,
  List<double>? minSizes,
  List<double>? maxSizes,
}) {
  final options = [
    for (var i = 0; i < count; i++)
      panes?.elementAtOrNull(i) ?? const RefractionResizablePaneOptions(),
  ];
  RefractionPaneSize? percent(List<double>? list, int index) =>
      switch (list?.elementAtOrNull(index)) {
        final value? => .percent(value),
        null => null,
      };
  final listed = defaultSizes?.length == count ? defaultSizes : null;
  final sizes = [
    for (final (i, option) in options.indexed)
      option.defaultSize ?? percent(listed, i),
  ];
  final without = sizes.where((size) => size == null).length;
  var left = 100.0;
  for (final size in sizes) {
    if (size != null && !size.inPixels) left -= size.value;
  }
  return [
    for (final (i, option) in options.indexed)
      (
        size: sizes[i] ?? .percent(math.max(0, left) / without),
        min: option.minSize ?? percent(minSizes, i) ?? const .percent(0),
        max: option.maxSize ?? percent(maxSizes, i),
        collapsible: option.collapsible,
        rail: option.collapsedSize,
      ),
  ];
}

/// A panel as it was: what it has back when it returns to the layout.
typedef KeptPane = ({double size, double open, bool collapsed, bool inPixels});

/// Where the panels of a split view stand, and where they stand after a handle
/// has moved. Nothing in it changes: each move gives a new one.
///
/// The web's `createResizableLayout` does the same sums.
@immutable
class PaneSizes {
  final List<PaneRule> panes;

  /// Pixels for a panel whose size is in pixels, and for the others percentages
  /// of the room that those leave. A closed panel has 0.
  final List<double> sizes;

  final List<bool> collapsed;

  /// The sizes with which the closed panels open again.
  final List<double> open;

  /// How many pixels the panels share.
  final double room;

  const PaneSizes({
    required this.panes,
    required this.sizes,
    required this.collapsed,
    required this.open,
    this.room = 0,
  });

  /// The panels as [panes] says, those in [collapsed] closed.
  factory PaneSizes.initial(
    List<PaneRule> panes, [
    List<bool> collapsed = const [],
  ]) {
    final sizes = [for (final pane in panes) pane.size.value];
    return PaneSizes(
      panes: panes,
      sizes: sizes,
      collapsed: List.filled(panes.length, false),
      open: sizes,
    ).withCollapsed(collapsed);
  }

  /// The panels as [panes] says, of which each one that was there before stands
  /// in [kept]. Those that are [coming] back have their former share of the
  /// room, and the others keep the ratio between them.
  factory PaneSizes.carriedOver(
    List<PaneRule> panes, {
    required List<KeptPane?> kept,
    required List<bool> coming,
    double room = 0,
  }) {
    final known = [
      for (final (i, pane) in kept.indexed)
        // Pixels say nothing about percentages, nor the other way round.
        pane?.inPixels == panes[i].size.inPixels ? pane : null,
    ];
    final collapsed = [
      for (final (i, pane) in known.indexed)
        panes[i].collapsible && (pane?.collapsed ?? false),
    ];
    final sizes = [
      for (final (i, pane) in known.indexed)
        collapsed[i] ? 0.0 : pane?.size ?? panes[i].size.value,
    ];
    List<int> among({required bool back}) => [
      for (var i = 0; i < panes.length; i++)
        if (!panes[i].size.inPixels && !collapsed[i] && coming[i] == back) i,
    ];
    void scale(List<int> group, double to) {
      final total = _sum([for (final i in group) sizes[i]]);
      for (final i in group) {
        sizes[i] = _round(
          total > 0 ? sizes[i] / total * to : to / group.length,
        );
      }
    }

    final staying = among(back: false);
    final returning = among(back: true);
    final given = staying.isEmpty
        ? 100.0
        : math.min(100.0, _sum([for (final i in returning) sizes[i]]));
    scale(returning, given);
    scale(staying, 100 - given);
    return PaneSizes(
      panes: panes,
      sizes: sizes,
      collapsed: collapsed,
      open: [
        for (final (i, pane) in known.indexed)
          collapsed[i] ? pane!.open : sizes[i],
      ],
      room: room,
    );
  }

  /// What the panel at [index] has back when it leaves and returns.
  KeptPane keptAt(int index) => (
    size: sizes[index],
    open: open[index],
    collapsed: collapsed[index],
    inPixels: _isPx(index),
  );

  PaneSizes _with({
    List<PaneRule>? panes,
    List<double>? sizes,
    List<bool>? collapsed,
    List<double>? open,
    double? room,
  }) => PaneSizes(
    panes: panes ?? this.panes,
    sizes: sizes ?? this.sizes,
    collapsed: collapsed ?? this.collapsed,
    open: open ?? this.open,
    room: room ?? this.room,
  );

  PaneSizes withRules(List<PaneRule> panes) => _with(panes: panes);

  PaneSizes inRoom(double room) => _with(room: room);

  bool _isPx(int index) => panes[index].size.inPixels;

  bool _isShared(int index) => !_isPx(index) && !collapsed[index];

  // Lengths are compared in pixels where any size is given in them, and in
  // percent otherwise, so that percentages come out as they went in.

  bool get _inPixels => panes.any(
    (pane) =>
        pane.size.inPixels ||
        pane.min.inPixels ||
        (pane.max?.inPixels ?? false) ||
        (pane.collapsible && pane.rail.inPixels),
  );

  double get _whole => _inPixels ? room : 100;

  double _real(RefractionPaneSize size) =>
      size.inPixels || !_inPixels ? size.value : size.value / 100 * room;

  double _rail(int index) => _real(panes[index].rail);

  double _min(int index) {
    final min = _real(panes[index].min);
    return panes[index].collapsible ? math.max(min, _rail(index)) : min;
  }

  double _max(int index) => switch (panes[index].max) {
    final max? => _real(max),
    null => _whole,
  };

  List<double> get _drawn {
    if (_inPixels) return place();
    final rails = _sum([
      for (var i = 0; i < panes.length; i++)
        if (collapsed[i]) _rail(i),
    ]);
    return [
      for (var i = 0; i < panes.length; i++)
        if (collapsed[i])
          _rail(i)
        else
          rails == 0 ? sizes[i] : sizes[i] * (100 - rails) / 100,
    ];
  }

  /// How long each panel is drawn, in pixels. Together they fill the [room].
  ///
  /// A limit counts here too where the room can get too narrow for it: not
  /// between percentages, which stay in their ratio.
  List<double> place() {
    final count = panes.length;
    double px(RefractionPaneSize size) =>
        size.inPixels ? size.value : size.value / 100 * room;
    bool holds(int i, RefractionPaneSize limit) => limit.inPixels || _isPx(i);
    final least = [
      for (var i = 0; i < count; i++)
        if (collapsed[i])
          px(panes[i].rail)
        else
          holds(i, panes[i].min) ? px(panes[i].min) : 0.0,
    ];
    final most = [
      for (var i = 0; i < count; i++)
        if (panes[i].max case final max? when !collapsed[i] && holds(i, max))
          math.max(px(max), least[i])
        else
          double.infinity,
    ];

    // Where every open panel is in pixels, the last one takes what is left.
    var growing = [
      for (var i = 0; i < count; i++)
        if (_isShared(i)) i,
    ];
    if (growing.isEmpty && collapsed.contains(false)) {
      growing = [collapsed.lastIndexOf(false)];
    }
    final lengths = [
      for (var i = 0; i < count; i++)
        if (collapsed[i])
          least[i]
        else if (_isPx(i))
          sizes[i].clamp(least[i], most[i])
        else
          0.0,
    ];
    final fixed = [
      for (var i = 0; i < count; i++)
        if (!growing.contains(i)) i,
    ];

    // Panels in pixels give way first, down to their own smallest size.
    var missing =
        _sum([for (final i in fixed) lengths[i]]) +
        _sum([for (final i in growing) least[i]]) -
        room;
    while (missing > 0.01) {
      final giving = [
        for (final i in fixed)
          if (lengths[i] > least[i]) i,
      ];
      if (giving.isEmpty) break;
      final total = _sum([for (final i in giving) lengths[i]]);
      final asked = missing;
      for (final i in giving) {
        final given = math.min(
          asked * lengths[i] / total,
          lengths[i] - least[i],
        );
        lengths[i] -= given;
        missing -= given;
      }
    }

    // The rest is shared; a panel at its limit leaves the others to share again.
    var rest = room - _sum([for (final i in fixed) lengths[i]]);
    final sharing = [...growing];
    double weight(int i) => _isPx(i) ? 1 : sizes[i];
    while (sharing.isNotEmpty) {
      final total = _sum([for (final i in sharing) weight(i)]);
      double part(int i) =>
          total > 0 ? rest * weight(i) / total : rest / sharing.length;
      final short = sharing.where((i) => part(i) < least[i]).toList();
      final long = sharing.where((i) => part(i) > most[i]).toList();
      final stopped = short.isNotEmpty ? short : long;
      if (stopped.isEmpty) {
        for (final i in sharing) {
          lengths[i] = part(i);
        }
        break;
      }
      for (final i in stopped) {
        lengths[i] = short.isNotEmpty ? least[i] : most[i];
      }
      rest -= _sum([for (final i in stopped) lengths[i]]);
      sharing.removeWhere(stopped.contains);
    }

    final total = _sum(lengths);
    // Not even the smallest sizes fit.
    if (total > room + 0.01) {
      return [for (final length in lengths) length * room / total];
    }
    // Every panel is at its largest: the last one that shares fills the room.
    // Where all are closed there is none, and the room stays empty.
    if (growing.isNotEmpty) lengths[growing.last] += math.max(0, room - total);
    return lengths;
  }

  /// With [percent] of the whole more for the panel before a handle, as far as
  /// the limits of both panels allow. One that can collapse does so below the
  /// middle between its smallest size and what is left of it.
  PaneSizes moved(int index, double percent) {
    final from = _drawn;
    final after = index + 1;
    final total = from[index] + from[after];
    final wanted = from[index] + (_inPixels ? percent / 100 * room : percent);

    bool closes(int pane, double size, int other) =>
        panes[pane].collapsible &&
        (size <= _rail(pane) + 0.01 || size < (_min(pane) + _rail(pane)) / 2) &&
        total - _rail(pane) <= _max(other);
    final first = closes(index, wanted, after);
    final second = !first && closes(after, total - wanted, index);

    final double size;
    if (first) {
      size = _rail(index);
    } else if (second) {
      size = total - _rail(after);
    } else {
      final fitting = _clamp(wanted, _min(index), _max(index));
      // What the panel after the handle cannot take stays with this one.
      size = total - _clamp(total - fitting, _min(after), _max(after));
    }

    final drawn = [...from]
      ..[index] = size
      ..[after] = total - size;
    final closed = [...collapsed]
      ..[index] = first
      ..[after] = second;
    final shared = _sum([
      for (var i = 0; i < panes.length; i++)
        if (!_isPx(i) && !closed[i]) drawn[i],
    ]);
    // Percentages of a layout without anything else in it need no sums.
    final plain = !_inPixels && !closed.contains(true);
    return _with(
      collapsed: closed,
      open: [
        for (var i = 0; i < panes.length; i++)
          closed[i] && !collapsed[i] ? sizes[i] : open[i],
      ],
      sizes: [
        for (var i = 0; i < panes.length; i++)
          if (closed[i])
            0.0
          else if (plain)
            drawn[i]
          else if (_isPx(i))
            _round(drawn[i])
          else
            shared > 0 ? _round(drawn[i] / shared * 100) : 0.0,
      ],
    );
  }

  /// With [next] closed, one entry for each panel. A panel in percent leaves
  /// its room to the one beside it, or else to all the others in percent.
  PaneSizes withCollapsed(List<bool> next) {
    var result = this;
    for (var i = 0; i < panes.length; i++) {
      final close = panes[i].collapsible && i < next.length && next[i];
      if (close != result.collapsed[i]) result = result._toggled(i);
    }
    return result;
  }

  PaneSizes _toggled(int index) {
    final sizes = [...this.sizes];
    final open = [...this.open];
    final close = !collapsed[index];

    bool takes(int other) =>
        other != index &&
        other >= 0 &&
        other < panes.length &&
        _isShared(other);
    final beside = [index + 1, index - 1].where(takes).take(1).toList();
    final among = _isPx(index)
        ? const <int>[]
        : beside.isNotEmpty
        ? beside
        : [
            for (var i = 0; i < panes.length; i++)
              if (takes(i)) i,
          ];
    final given = _sum([for (final other in among) sizes[other]]);
    void share(double amount) {
      for (final other in among) {
        final part = given > 0 ? sizes[other] / given : 1 / among.length;
        sizes[other] = _round(sizes[other] + amount * part);
      }
    }

    if (close) {
      open[index] = sizes[index];
      share(sizes[index]);
      sizes[index] = 0;
    } else if (_isPx(index)) {
      sizes[index] = open[index];
    } else if (among.isEmpty) {
      sizes[index] = 100;
    } else {
      double inPercent(double length) => _whole > 0 ? length / _whole * 100 : 0;
      final spare =
          given - _sum([for (final other in among) inPercent(_min(other))]);
      sizes[index] = _clamp(
        math.min(open[index], spare),
        math.min(inPercent(_min(index)), given),
        given,
      );
      share(-sizes[index]);
    }
    return _with(
      sizes: sizes,
      open: open,
      collapsed: [...collapsed]..[index] = close,
    );
  }

  /// The panel beside a handle that the Enter key closes and opens.
  int? collapsibleAt(int index) => panes[index].collapsible
      ? index
      : panes[index + 1].collapsible
      ? index + 1
      : null;

  PaneSizes toggledAt(int index) => switch (collapsibleAt(index)) {
    final pane? => _toggled(pane),
    null => this,
  };

  /// After one step of [percent], which is less than zero towards the start.
  /// Away from a closed panel it opens that one: a step would be too short.
  PaneSizes stepped(int index, double percent) {
    if (percent > 0 && collapsed[index]) return _toggled(index);
    if (percent < 0 && collapsed[index + 1]) return _toggled(index + 1);
    return moved(index, percent);
  }

  /// With a handle as far as it goes, to the start or to the [end].
  PaneSizes movedToLimit(int index, {required bool end}) {
    final drawn = _drawn;
    final total = drawn[index] + drawn[index + 1];
    double least(int pane) =>
        panes[pane].collapsible ? _rail(pane) : _min(pane);
    final to = end
        ? math.min(_max(index), total - least(index + 1))
        : math.max(least(index), total - _max(index + 1));
    final whole = _whole;
    return whole > 0 ? moved(index, (to - drawn[index]) / whole * 100) : this;
  }

  /// How much of the whole the panel before a handle has, in percent.
  double percentAt(int index) => _whole > 0 ? _drawn[index] * 100 / _whole : 0;

  static double _sum(List<double> values) =>
      values.fold(0, (total, value) => total + value);

  /// Without the tail of digits that dividing leaves behind.
  static double _round(double value) => (value * 1000).round() / 1000;

  /// Limits that contradict each other are no error.
  static double _clamp(double value, double min, double max) =>
      math.min(math.max(value, min), max);
}
