class LevelObject {
  final int id;
  final String name;
  final String type; // Tiled 'class'
  final double x;
  final double y;
  final double width;
  final double height;
  final Map<String, dynamic> properties;

  LevelObject({
    required this.id,
    required this.name,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.properties,
  });

  // x and y are the top left corner of the rectangle drawn in Tiled
  double get centerX => x + width / 2;
  double get centerY => y + height / 2;
}

class LevelObjectLayer {
  final String name;
  final List<LevelObject> objects;
  // tile layer the objects belong to, set with the custom property 'floor' on the object layer in Tiled
  final int floor;

  LevelObjectLayer({required this.name, required this.objects, this.floor = 0});

}