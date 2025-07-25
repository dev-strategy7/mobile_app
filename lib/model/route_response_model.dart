class RouteResponse {
  final List<RouteFeature> features;
  final List<double> bbox;
  final Metadata? metadata;

  RouteResponse({required this.features, required this.bbox,  this.metadata,});

  factory RouteResponse.fromJson(Map<String, dynamic> json) {
    return RouteResponse(
      features: (json['features'] as List)
          .map((e) => RouteFeature.fromJson(e))
          .toList(),
      bbox: List<double>.from(json['bbox']),
      metadata: json['metadata'] != null
          ? Metadata.fromJson(json['metadata'])
          : null,
    );
  }
}

class RouteFeature {
  final String type;
  final RouteGeometry geometry;
  final RouteProperties properties;

  RouteFeature({
    required this.type,
    required this.geometry,
    required this.properties,
  });

  factory RouteFeature.fromJson(Map<String, dynamic> json) {
    return RouteFeature(
      type: json['type'],
      geometry: RouteGeometry.fromJson(json['geometry']),
      properties: RouteProperties.fromJson(json['properties']),
    );
  }
}

class RouteGeometry {
  final String type;
  final List<List<double>> coordinates;

  RouteGeometry({required this.type, required this.coordinates});

  factory RouteGeometry.fromJson(Map<String, dynamic> json) {
    return RouteGeometry(
      type: json['type'],
      coordinates: List<List<double>>.from(json['coordinates']
          .map((item) => List<double>.from(item))),
    );
  }
}

class RouteProperties {
  final List<RouteSegment> segments;
  final RouteSummary summary;

  RouteProperties({required this.segments, required this.summary});

  factory RouteProperties.fromJson(Map<String, dynamic> json) {
    return RouteProperties(
      segments: (json['segments'] as List)
          .map((e) => RouteSegment.fromJson(e))
          .toList(),
      summary: RouteSummary.fromJson(json['summary']),
    );
  }
}

class RouteSegment {
  final double distance;
  final double duration;
  final List<RouteStep> steps;

  RouteSegment({
    required this.distance,
    required this.duration,
    required this.steps,
  });

  factory RouteSegment.fromJson(Map<String, dynamic> json) {
    return RouteSegment(
      distance: (json['distance'] as num).toDouble(),
      duration: (json['duration'] as num).toDouble(),
      steps: (json['steps'] as List)
          .map((e) => RouteStep.fromJson(e))
          .toList(),
    );
  }
}

class RouteStep {
  final String instruction;
  final double distance;
  final double duration;
  final List<int> wayPoints;

  RouteStep({
    required this.instruction,
    required this.distance,
    required this.duration,
    required this.wayPoints,
  });

  factory RouteStep.fromJson(Map<String, dynamic> json) {
    return RouteStep(
      instruction: json['instruction'],
      distance: (json['distance'] as num).toDouble(),
      duration: (json['duration'] as num).toDouble(),
      wayPoints: List<int>.from(json['way_points']),
    );
  }
}

class RouteSummary {
  final double distance;
  final double duration;

  RouteSummary({
    required this.distance,
    required this.duration,
  });

  factory RouteSummary.fromJson(Map<String, dynamic> json) {
    return RouteSummary(
      distance: (json['distance'] as num).toDouble(),
      duration: (json['duration'] as num).toDouble(),
    );
  }
}
class Metadata {
  final String service;
  final String attribution;
  final int timestamp;
  final Query query;
  final Engine engine;

  Metadata({
    required this.service,
    required this.attribution,
    required this.timestamp,
    required this.query,
    required this.engine,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) => Metadata(
    service: json['service'],
    attribution: json['attribution'],
    timestamp: json['timestamp'],
    query: Query.fromJson(json['query']),
    engine: Engine.fromJson(json['engine']),
  );
}

class Query {
  final List<List<double>> coordinates;
  final String profile;
  final String format;

  Query({
    required this.coordinates,
    required this.profile,
    required this.format,
  });

  factory Query.fromJson(Map<String, dynamic> json) => Query(
    coordinates: (json['coordinates'] as List)
        .map((c) => List<double>.from(c))
        .toList(),
    profile: json['profile'],
    format: json['format'],
  );
}

class Engine {
  final String version;
  final String buildDate;

  Engine({
    required this.version,
    required this.buildDate,
  });

  factory Engine.fromJson(Map<String, dynamic> json) => Engine(
    version: json['version'],
    buildDate: json['build_date'],
  );
}
