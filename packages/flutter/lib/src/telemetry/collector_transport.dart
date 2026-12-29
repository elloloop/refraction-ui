/// How a request reaches the collector, and what the platform says of the page,
/// chosen per platform behind one surface.
library;

export 'collector_transport_stub.dart'
    if (dart.library.io) 'collector_transport_io.dart'
    if (dart.library.js_interop) 'collector_transport_web.dart';
