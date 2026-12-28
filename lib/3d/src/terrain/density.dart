
import 'package:thermion_dart/thermion_dart.dart';
import 'package:vector_math/vector_math_64.dart';


//The typedef gives "a function that takes a position and returns a density" a short name. The other files then write DensityFunction density instead of double Function(Vector3 p) density
typedef DensityFunction = double Function(Vector3 v);

//density does not tell anything about physical density, but it properties (air, solid, surface)
//calculates the distance to the center of the sphere 0=surface, -1 or negative is outside, +1 or positive is inside
double sphereDensity(Vector3 v){
  final Vector3 center = Vector3(15,15,15); //center of the sphere
  const double radius = 100;
  return radius - v.distanceTo(center);
}

double terrainDensity(Vector3 p) {
  const double groundHeight = 6;
  return groundHeight - p.y; //p is a noise value later)
}