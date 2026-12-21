import 'dart:math'; // for min() and max()

import 'package:mpg_achievements_app/3d/src/components/position_component_3d.dart';
import 'package:mpg_achievements_app/core/physics/collision_block3D.dart';
import 'package:mpg_achievements_app/core/physics/hitbox3d/collision_callbacks3D.dart';
import 'package:mpg_achievements_app/core/physics/hitbox3d/shapes/rectangle_hitbox3d.dart';
import 'package:vector_math/vector_math_64.dart';

// Adds gravity, forces and block collisions to a component.
// "on" means: only usable on a PositionComponent3d that also has CollisionCallbacks3D
mixin Physicsbody on PositionComponent3d, CollisionCallbacks3D {

  double mass = 1.0;
  Vector3 force = Vector3(0, 0, 0);
  Vector3 gravity = Vector3(0, -1, 0);
  // sum of all accelerations of the current frame, cleared after every update
  final Vector3 acceleration = Vector3.zero();
  static const double maxStepHeight = 0.3;
  // tiny overlap that is left on purpose, so the collision stays active and doesn't start and end all the time
  static const double skin = 0.01;


  // no body: the class that uses this mixin has to provide the hitbox (GameCharacter does)
  RectangleHitbox3D get hitbox;
  // bounding boxes of all blocks the body is touching right now, other things like NPCs are filtered out
  Iterable<Aabb3> get _touchedBlocks =>
      activeCollisions.whereType<CollisionBlock3D>().map((b) => b.hitbox.aabb);
  // how far body and block overlap along x and z: smaller right edge - larger left edge, negative = no overlap
  double _overlapX(Aabb3 block) =>
      min(hitbox.aabb.max.x, block.max.x) - max(hitbox.aabb.min.x, block.min.x);
  double _overlapZ(Aabb3 block) =>
      min(hitbox.aabb.max.z, block.max.z) - max(hitbox.aabb.min.z, block.min.z);
  // how far the feet are below the top of the block
  double _feetDepth(Aabb3 block) => block.max.y - hitbox.aabb.min.y;
  // a block is ground if all four conditions are true
  bool _isGround(Aabb3 block) =>
      _feetDepth(block) > 0 && // the feet are not above the block
      _feetDepth(block) <= maxStepHeight && // the feet are only just below its top
      _overlapX(block) > 2 * skin && // the body really stands on it and doesn't just
      _overlapZ(block) > 2 * skin; // touch its side, otherwise it would stick to walls
  // Whether the body is currently standing on at least one ground block
  bool get isCollidingGround =>
      _touchedBlocks.any(_isGround);


  void applyForces(Vector3 force) {
    acceleration.add(force / mass); // a = F / m
  }

  void applyGravity() {
    acceleration.add(gravity * mass); // * mass makes no difference as long as mass is 1
  }

  void updatePhysics(double dt) {
    if (isCollidingGround) {
      applyGroundCollision(); // on the ground: no gravity, keep the feet on the surface
    } else {
      applyGravity(); // in the air: collect all accelerations ...
      applyForces(force);
      velocity.add(acceleration * dt);
    }

    acceleration.setZero(); // start the next frame at zero, otherwise falling gets faster and faster, can be a thing depending on world
  }

  // keeps the body on top of the ground
  void applyGroundCollision() {
    // only stop falling if no jump
    if (velocity.y > 0) return;

    for(final block in _touchedBlocks.where(_isGround)){ // every block the body stands on
      y += _feetDepth(block) - skin; // lift the feet to the top of the block, minus the tiny overlap
    }
  }

  // pushes the body out of walls, has to run before the ground check
  void applyWallCollisions(){
    for (final block in _touchedBlocks) {
      if (_feetDepth(block) <= maxStepHeight) continue; // ground, not a wall

      final overlapX = _overlapX(block); // how deep the body is inside along x
      final overlapZ = _overlapZ(block); // how deep the body is inside along z
      if (min(overlapX, overlapZ) <= 0) continue; // already pushed out
      if (max(overlapX, overlapZ) <= 2 * skin) continue; // only a corner

      if (overlapX < overlapZ) { // the smaller overlap is the side the body came in from
        final away = hitbox.aabb.center.x < block.center.x ? -1.0 : 1.0; // direction out of the block
        x += away * (overlapX - skin); // push out, but keep the tiny overlap
        if (velocity.x * away < 0) velocity.x = 0; // only stop speed into the wall, sliding along z still works
      } else { // came in along z, same steps as above
        final away = hitbox.aabb.center.z < block.center.z ? -1.0 : 1.0; // direction out of the block
        z += away * (overlapZ - skin); // push out, but keep the tiny overlap
        if (velocity.z * away < 0) velocity.z = 0; // only stop speed into the wall, sliding along x still works
      }
    }
  }

}
