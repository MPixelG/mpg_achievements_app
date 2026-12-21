import 'package:mpg_achievements_app/3d/src/components/position_component_3d.dart';
import 'package:mpg_achievements_app/core/physics/collision_block3D.dart';
import 'package:mpg_achievements_app/core/physics/hitbox3d/collision_callbacks3D.dart';
import 'package:vector_math/vector_math_64.dart';

mixin Physicsbody on PositionComponent3d, CollisionCallbacks3D {

  double mass = 1.0;
  Vector3 force = Vector3(0, 0, 0);
  Vector3 gravity = Vector3(0, -1, 0);
  // sum of all accelerations of the current frame, cleared after every update
  final Vector3 acceleration = Vector3.zero();

  // Whether the body is currently touching at least one ground block. Future needs checking where it touches. Update Hitboxsystem necessary
  bool get isCollidingGround =>
      activeCollisions.any((other) => other is CollisionBlock3D);


void applyForces(Vector3 force){

  acceleration.add(force/mass);

}

void applyGravity(){

acceleration.add(gravity*mass);

}

void updatePhysics(double dt){
  if(isCollidingGround) {
    applyGroundCollision();
  } else {
    applyGravity();
    applyForces(force);
    velocity.add(acceleration*dt);
  }

  acceleration.setZero();
}

void applyGroundCollision(){
  // only stop falling, a positive y velocity is a jump and has to survive
  if(velocity.y < 0) velocity.y = 0;
}

}