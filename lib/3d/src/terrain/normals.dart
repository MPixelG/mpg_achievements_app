
import 'package:vector_math/vector_math_64.dart';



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