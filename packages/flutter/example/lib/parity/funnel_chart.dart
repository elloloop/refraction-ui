import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _signUp = [
  RefractionFunnelStep(label: 'Visited the page', value: 12400),
  RefractionFunnelStep(label: 'Started to sign up', value: 5300),
  RefractionFunnelStep(label: 'Verified the address', value: 3900),
  RefractionFunnelStep(label: 'Paid', value: 820),
];

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => const RefractionFunnelChart(steps: _signUp),
  'described': (_) => const RefractionFunnelChart(
    steps: [
      RefractionFunnelStep(
        label: 'Read the guide',
        description: 'Opened the first page',
        value: 900,
      ),
      RefractionFunnelStep(
        label: 'Tried an example',
        description: 'Ran at least one example in the browser',
        value: 450,
      ),
      RefractionFunnelStep(label: 'Asked a question', value: 45),
    ],
  ),
  'formatted': (_) => RefractionFunnelChart(
    steps: _signUp,
    formatValue: (n) => '${n.round()} people',
    formatPercent: (n) => '${n.round()} pct',
    shareLabel: (share) => '$share of everyone',
    conversionLabel: (percent) => '$percent carried on',
    droppedLabel: (count) => '$count left',
  ),
  'gained': (_) => const RefractionFunnelChart(
    steps: [
      RefractionFunnelStep(label: 'Invitations sent', value: 40),
      RefractionFunnelStep(label: 'People who joined', value: 65),
      RefractionFunnelStep(label: 'Still active', value: 65),
    ],
  ),
  'tiny': (_) => const RefractionFunnelChart(
    steps: [
      RefractionFunnelStep(label: 'Everyone', value: 1000000),
      RefractionFunnelStep(label: 'A very few', value: 3),
      RefractionFunnelStep(label: 'Nobody', value: 0),
      RefractionFunnelStep(label: 'After nobody', value: 0),
    ],
  ),
  'long': (_) => const RefractionFunnelChart(
    steps: [
      RefractionFunnelStep(
        label:
            'Opened the invitation that Grace Hopper sent to the whole engineering group last spring',
        value: 1234567,
      ),
      RefractionFunnelStep(
        label: 'Answered',
        description:
            'A long description that has to wrap onto a second line on a narrow screen',
        value: 7,
      ),
    ],
  ),
  'empty': (_) => const RefractionFunnelChart(steps: []),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionFunnelChart(steps: _signUp),
  ),
};
