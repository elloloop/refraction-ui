import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _frame({
  double? scale,
  RefractionDeviceType device = RefractionDeviceType.iphone,
  RefractionDeviceOrientation orientation =
      RefractionDeviceOrientation.portrait,
}) => RefractionDeviceFrame(
  device: device,
  orientation: orientation,
  style: RefractionDeviceFrameStyle(scale: scale),
  child: const Padding(
    padding: EdgeInsets.fromLTRB(24, 48, 24, 0),
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: Text('Good morning, Ada'),
    ),
  ),
);

Widget _row(List<Widget> children) =>
    Wrap(spacing: 16, runSpacing: 16, children: children);

final Map<String, WidgetBuilder> examples = {
  'phones': (_) => _row([
    _frame(scale: 0.4),
    _frame(scale: 0.4, device: RefractionDeviceType.androidPhone),
  ]),
  'tablets': (_) => _row([
    _frame(scale: 0.3, device: RefractionDeviceType.ipad),
    _frame(scale: 0.25, device: RefractionDeviceType.androidTablet),
  ]),
  'turned': (_) => _row([
    _frame(scale: 0.4, orientation: RefractionDeviceOrientation.landscape),
    _frame(
      scale: 0.4,
      device: RefractionDeviceType.androidPhone,
      orientation: RefractionDeviceOrientation.landscape,
    ),
    _frame(
      scale: 0.3,
      device: RefractionDeviceType.ipad,
      orientation: RefractionDeviceOrientation.landscape,
    ),
  ]),
  'real': (_) => _frame(),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(width: 340, child: _row([_frame(scale: 0.4)])),
  ),
};
