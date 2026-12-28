import 'package:mpg_achievements_app/3d/src/terrain/normals.dart';
import 'package:thermion_dart/thermion_dart.dart';
import 'package:vector_math/vector_math_64.dart';

class MeshData {
  final List<double> vertices = []; // x, y, z for every vertex
  final List<double> normals = []; // x, y, z for every vertex
  final List<double> colors = []; // r, g, b, a for every vertex
  final List<int> indices = []; // 3 vertex numbers per triangle
}
  void addTriangles(
    MeshData mesh,
    List<List<Vector3>> triangles,
    Vector3 cellOrigin,
    double voxelSize,
  ) {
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

//Vector that points straight out of triangle is normalised
Vector3 flatNormal(Vector3 a, Vector3 b, Vector3 c) =>
    (b - a).cross(c - a).normalized();
//for smoother look do use the density of the vertices
/*Step a tiny distance h to the right and to the left, and compare the two densities. The difference shows how the density changes along x.
Do the same for y and z. The three differences together (the "gradient") point to where the density grows fastest, which is into the ground.
The normal points out of the ground, so turn the arrow around with a minus sign and shrink it to length 1.*/

Vector3 smoothNormal(Vector3 p, double Function(Vector3 p) density,
    {double h = 0.01}) {
  final Vector3 gradient = Vector3(
    density(p + Vector3(h, 0, 0)) - density(p - Vector3(h, 0, 0)),
    density(p + Vector3(0, h, 0)) - density(p - Vector3(0, h, 0)),
    density(p + Vector3(0, 0, h)) - density(p - Vector3(0, 0, h)),
  );
  return -gradient.normalized();
}




