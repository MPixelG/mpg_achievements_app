import 'package:mpg_achievements_app/3d/src/terrain/normals.dart';
import 'package:vector_math/vector_math_64.dart';

class MeshData {
  final List<double> vertices = []; // x, y, z for every vertex
  final List<double> normals = []; // x, y, z for every vertex
  final List<double> colors = []; // r, g, b, a for every vertex
  final List<int> indices = []; // 3 vertex numbers per triangle
}

void addTriangles(MeshData mesh, List<List<Vector3>> triangles,
    Vector3 cellOrigin, double voxelSize) {
  for (final List<Vector3> triangle in triangles) {
    final Vector3 normal = flatNormal(triangle[0], triangle[1], triangle[2]);
    for (final Vector3 local in triangle) {
      final Vector3 world = cellOrigin + local * voxelSize;
      // the number of vertices so far is the number of this new vertex
      //vertices says where the points are, and indices says which points belong together.
      //~/ is division without the remainder
      //Every vertex takes 3 slots, so vertices.length ~/ 3 is how many vertices are already in the list
      mesh.indices.add(mesh.vertices.length ~/ 3);
      mesh.vertices.addAll([world.x, world.y, world.z]);
      mesh.normals.addAll([normal.x, normal.y, normal.z]);
      mesh.colors.addAll([0.35, 0.6, 0.25, 1.0]); // green
    }
  }
}
