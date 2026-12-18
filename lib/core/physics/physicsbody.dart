import 'package:mpg_achievements_app/3d/src/components/position_component_3d.dart';
import 'package:mpg_achievements_app/core/physics/hitbox3d/collision_callbacks3D.dart';
import 'package:vector_math/vector_math_64.dart';

mixin Physicsbody on PositionComponent3d, CollisionCallbacks3D {

  double mass = 1.0;
  Vector3 force = Vector3(0, 0, 0);
  Vector3 gravity = Vector3(0, -0.001, 0);
  late Vector3 acceleration = Vector3.zero();




void applyForces(Vector3 force){

  acceleration.add(force/mass);

}

void applyGravity(){

acceleration.add(gravity*mass);

}

void updatePhysics(double dt){
  if(isColliding) {
    applyGravity();
  }
  applyForces(force);
  velocity.add(acceleration*dt);


}

void applyCollision(){
  velocity = Vector3.zero();
  acceleration = Vector3.zero();

}

}