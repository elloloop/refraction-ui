import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Side by side', type: RefractionResizableLayout)
Widget sideBySideResizableLayoutUseCase(BuildContext context) {
  return const _Frame(
    child: RefractionResizableLayout(
      defaultSizes: [35, 65],
      minSizes: [20, 40],
      dividerLabel: 'Width of the list',
      children: [_Notes(), _Note()],
    ),
  );
}

@widgetbook.UseCase(
  name: 'One above the other',
  type: RefractionResizableLayout,
)
Widget verticalResizableLayoutUseCase(BuildContext context) {
  return const _Frame(
    child: RefractionResizableLayout(
      orientation: Axis.vertical,
      defaultSizes: [60, 40],
      minSizes: [30, 20],
      children: [_Note(), _Notes()],
    ),
  );
}

/// The list has a width in pixels. Drag the line to the edge, press Enter on it
/// or press the button to leave only its icons.
@widgetbook.UseCase(name: 'A list that closes', type: RefractionResizableLayout)
Widget collapsingResizableLayoutUseCase(BuildContext context) {
  return const _Frame(child: _CollapsingList());
}

/// The list has its size again when it returns.
@widgetbook.UseCase(
  name: 'A panel that comes and goes',
  type: RefractionResizableLayout,
)
Widget returningResizableLayoutUseCase(BuildContext context) {
  return const _Frame(child: _ReturningPanel());
}

@widgetbook.UseCase(name: 'Branded', type: RefractionResizableLayout)
Widget brandedResizableLayoutUseCase(BuildContext context) {
  final colors = context.refractionTheme.colors;
  return _Frame(
    child: RefractionResizableLayout(
      defaultSizes: const [35, 65],
      style: RefractionResizableLayoutStyle(
        dividerColor: colors.primary,
        dividerActiveColor: colors.foreground,
        dividerWidth: 3,
        dividerActiveWidth: 7,
        dividerExtent: 16,
      ),
      children: const [_Notes(), _Note()],
    ),
  );
}

class _Frame extends StatelessWidget {
  final Widget child;
  const _Frame({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 320,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(color: theme.colors.border),
            borderRadius: BorderRadius.circular(theme.borderRadius),
          ),
          child: child,
        ),
      ),
    );
  }
}

const _titles = ['Reading list', 'Garden plan', 'Trip to the coast'];

class _Notes extends StatelessWidget {
  const _Notes({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final title in _titles)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              spacing: 8,
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
                // Only the icons have room in the strip.
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  final Widget? action;
  const _Note({super.key, this.action});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (action case final action?)
          Align(alignment: AlignmentDirectional.centerStart, child: action),
        Text('Garden plan', style: theme.resolvedTypography.title),
        const SizedBox(height: 8),
        Text(
          'Beans along the fence, herbs by the kitchen door, and the tall '
          'sunflowers where they take no light from the rest.',
          style: TextStyle(color: theme.colors.mutedForeground),
        ),
      ],
    );
  }
}

class _CollapsingList extends StatefulWidget {
  const _CollapsingList();

  @override
  State<_CollapsingList> createState() => _CollapsingListState();
}

class _CollapsingListState extends State<_CollapsingList> {
  List<bool> _collapsed = [false, false];

  @override
  Widget build(BuildContext context) {
    final [closed, _] = _collapsed;
    return RefractionResizableLayout(
      panes: const [
        RefractionResizablePaneOptions(
          defaultSize: .px(200),
          minSize: .px(140),
          maxSize: .percent(50),
          collapsible: true,
          collapsedSize: .px(48),
        ),
        RefractionResizablePaneOptions(),
      ],
      collapsed: _collapsed,
      onCollapsedChanged: (value) => setState(() => _collapsed = value),
      dividerLabel: 'Width of the list',
      children: [
        const _Notes(),
        _Note(
          action: RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () => setState(() => _collapsed = [!closed, false]),
            child: Text(closed ? 'Show the list' : 'Hide the list'),
          ),
        ),
      ],
    );
  }
}

class _ReturningPanel extends StatefulWidget {
  const _ReturningPanel();

  @override
  State<_ReturningPanel> createState() => _ReturningPanelState();
}

class _ReturningPanelState extends State<_ReturningPanel> {
  bool _shown = true;

  @override
  Widget build(BuildContext context) {
    return RefractionResizableLayout(
      defaultSizes: _shown ? const [35, 65] : null,
      children: [
        if (_shown) const _Notes(key: ValueKey('list')),
        _Note(
          key: const ValueKey('note'),
          action: RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () => setState(() => _shown = !_shown),
            child: Text(_shown ? 'Take the list away' : 'Bring the list back'),
          ),
        ),
      ],
    );
  }
}
