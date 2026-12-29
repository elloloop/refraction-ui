import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class _Example extends StatefulWidget {
  const _Example({this.latestLabel, this.atEnd = false, this.receive = false});

  final String? latestLabel;
  final bool atEnd;
  final bool receive;

  @override
  State<_Example> createState() => _ExampleState();
}

class _ExampleState extends State<_Example> {
  final _scroll = ScrollController();
  late final _latest = RefractionJumpToLatestController(
    scrollController: _scroll,
    count: 20,
  );
  int _count = 20;

  @override
  void initState() {
    super.initState();
    if (widget.atEnd) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scroll.jumpTo(_scroll.position.maxScrollExtent),
      );
    }
  }

  @override
  void dispose() {
    _latest.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _receive(int more) {
    setState(() => _count += more);
    _latest.updateCount(_count);
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.latestLabel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.receive)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              spacing: 8,
              children: [
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  onPressed: () => _receive(1),
                  child: const Text('Receive one'),
                ),
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  onPressed: () => _receive(3),
                  child: const Text('Receive three'),
                ),
              ],
            ),
          ),
        Container(
          height: 320,
          decoration: BoxDecoration(
            border: Border.all(color: context.refractionColors.border),
          ),
          child: Stack(
            children: [
              ListView.builder(
                controller: _scroll,
                padding: EdgeInsets.zero,
                itemCount: _count,
                itemExtent: 40,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text('Message ${i + 1}'),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: Center(
                  child: label == null
                      ? RefractionJumpToLatest(controller: _latest)
                      : RefractionJumpToLatest(
                          controller: _latest,
                          latestLabel: label,
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final Map<String, WidgetBuilder> examples = {
  'states': (context) => const _Example(),
  'arrivals': (context) => const _Example(receive: true),
  'labels': (context) => const _Example(
    latestLabel:
        'Go back down to the newest message in this very long conversation about the engine',
  ),
  'at-end': (context) => const _Example(atEnd: true),
  'rtl': (context) =>
      const Directionality(textDirection: TextDirection.rtl, child: _Example()),
};
