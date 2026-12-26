import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// A [Wrap] of [grouped] and then [last], which follows the last of them on its
/// line. A screen reader reads [grouped] as one group, named [label], and [last]
/// beside it: a [Semantics] around [grouped] could only do so with a box of its
/// own, below which [last] would start a line.
class GroupedWrap extends Wrap {
  GroupedWrap({
    super.key,
    required this.label,
    required List<Widget> grouped,
    required Widget last,
    super.spacing,
    super.runAlignment,
    super.crossAxisAlignment,
  }) : super(
         children: [
           for (final child in grouped)
             Semantics(tagForChildren: _grouped, child: child),
           last,
         ],
       );

  /// The name of the group.
  final String label;

  static const _grouped = SemanticsTag('grouped');

  @override
  RenderWrap createRenderObject(BuildContext context) => _RenderGroupedWrap(
    label: label,
    direction: direction,
    alignment: alignment,
    spacing: spacing,
    runAlignment: runAlignment,
    runSpacing: runSpacing,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: textDirection ?? Directionality.of(context),
    verticalDirection: verticalDirection,
    clipBehavior: clipBehavior,
  );

  @override
  void updateRenderObject(BuildContext context, RenderWrap renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderGroupedWrap).label = label;
  }
}

class _RenderGroupedWrap extends RenderWrap {
  _RenderGroupedWrap({
    required String label,
    super.direction,
    super.alignment,
    super.spacing,
    super.runAlignment,
    super.runSpacing,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.clipBehavior,
  }) : _label = label;

  String _label;
  set label(String value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  SemanticsNode? _group;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..explicitChildNodes = true;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final grouped = <SemanticsNode>[];
    final beside = <SemanticsNode>[];
    for (final child in children) {
      (child.isTagged(GroupedWrap._grouped) ? grouped : beside).add(child);
    }
    if (grouped.isEmpty) {
      _group = null;
      super.assembleSemanticsNode(node, config, children);
      return;
    }
    final group = _group ??= SemanticsNode(showOnScreen: showOnScreen);
    group.rect = [
      for (final child in grouped)
        MatrixUtils.transformRect(
          child.transform ?? Matrix4.identity(),
          child.rect,
        ),
    ].reduce((all, next) => all.expandToInclude(next));
    node.updateWith(
      config: config,
      childrenInInversePaintOrder: [group, ...beside],
    );
    group.updateWith(
      config: SemanticsConfiguration()
        ..label = _label
        ..textDirection = textDirection,
      childrenInInversePaintOrder: grouped,
    );
  }

  @override
  void clearSemantics() {
    super.clearSemantics();
    _group = null;
  }
}
