import 'dart:async';

import 'package:mpg_achievements_app/3d/src/components/player.dart';
import 'package:mpg_achievements_app/3d/src/game.dart';
import 'package:mpg_achievements_app/3d/src/level/entity_factory.dart';
import 'package:mpg_achievements_app/3d/src/level/tiled_coordinates.dart';
import 'package:mpg_achievements_app/3d/src/level/tiled_level.dart';
import 'package:mpg_achievements_app/core/physics/collision_block3D.dart';
import 'package:thermion_flutter/thermion_flutter.dart';
import 'package:vector_math/vector_math_64.dart' as v64;

class LevelLoader {
  final PixelAdventure3D game = PixelAdventure3D.currentInstance;
  final ThermionViewer viewer;
  late final TiledLevel levelData;

  LevelLoader({
    required this.levelData,
    required this.viewer,
  });

  void init() {

  }

  //Iterates through tile layers and spawns 3D tile models in Thermion.
  //Every model file is loaded only once; each tile that uses it gets its own
  //instance, which shares geometry and textures with the loaded asset
  Future<void> spawnTiles() async {
    // 1. Collect the transforms of all tiles, grouped by model path
    final Map<String, List<v64.Matrix4>> tileTransformsByModel = {};

    for (
      int layerIndex = 0;
      layerIndex < levelData.layers.length;
      layerIndex++
    ) {
      final layer = levelData.layers[layerIndex];

      // Calculate a height offset based on the layer index
      // Layer 0 = 0m height, Layer 1 = 1m height, etc.
      // Adjust this multiplier based on how tall your blocks are
      final double yHeight = layerIndex * gridScale;

      for (final tile in layer.activeTiles) {
        // Get the model path associated with this tile GID
        final tileInfo = levelData.tilesetData[tile.gid];
        // Only spawn if we found a valid model path
        if (tileInfo == null || tileInfo.modelPath == null) continue;

        (tileTransformsByModel[tileInfo.modelPath!] ??= []).add(
          tileTransform(tile, yHeight),
        );
      }
    }

    // 2. Load each model once with one pre-allocated instance per tile
    for (final entry in tileTransformsByModel.entries) {
      final String modelPath = entry.key;
      final List<v64.Matrix4> transforms = entry.value;

      final sourceAsset = await viewer.loadGltf(
        modelPath,
        addToScene: false, // only the positioned instances are added
        initialInstances: transforms.length,
      );
      print("loaded $modelPath once for ${transforms.length} tiles");

      for (final transform in transforms) {
        // returns the pre-allocated instances one after another
        final instance = await sourceAsset.createInstance();

        // position first, then add, so it never shows up at the origin tile
        await instance.setTransform(transform);
        await viewer.addToScene(instance);
        final position = transform.getTranslation();
        print('tile spawn at ${position.x} ${position.y} ${position.z} ');

        //create Collisionbox3D
        final block = CollisionBlock3D(
          position: position,
          size: v64.Vector3(gridScale, gridScale, gridScale),
        );
        game.add(block);
      }
    }
  }

  Future<void> spawnObjects() async {
    // Iterate over all layers
    for (final layer in levelData.objectLayers) {
      // The height comes from the 'floor' property of the object layer
      // floor 0 = same height as the first tile layer, floor 1 = second tile layer, etc.
      final double yHeight = layer.floor * gridScale;

      for (final object in layer.objects) {
        //add nullcheck or default model
        final String name = object.name ?? 'Unknown';
        final String modelPath = object.properties['model_path'].toString();
        print(modelPath);

        // 1. Get raw value (could be String, num, or null)
        final rawOffset = object.properties['y_offset'];

        double objectOffset = 0.0;

        if (rawOffset is num) {
          objectOffset = rawOffset.toDouble();
        } else if (rawOffset is String) {
          objectOffset = double.tryParse(rawOffset) ?? 0.0;
        }
        final double finalY = yHeight + objectOffset;

        // 4. Position the model
        final position = tiledToWorld(object.centerX, object.centerY, finalY);
        //Object type
        final String type = object.type ?? 'Player';
        print(type);

        print('spawn object type at ${position.x} ${position.y} ${position.z} ');

        //Entity Factory looks at the
        final component = EntityFactory.create(
            type,
            position,
            Vector3.all(1.0),
            name,
            object.properties,
            );

        /*final player = Player(
            position: v64.Vector3(xPos, yPos, zPos),
            size: Vector3.all(1.0), // Player size
            asset: asset,
            );*/
          // the type is not registered in game.dart, the factory prints which one
          if (component == null) continue;
          print(component.position);

          // Add to Flame Game Loop
          game.add(component);
          // Optional: If you need to track the player in the loader
          if(component is Player) {
            print("player set!");
            game.player = component;
          }
        }

      }

      //todo add logic for different objects
    }
  }

/*
  void _spawnObjects(){
    //Here were look for all the objects which where added in our Spawnpoints Objectlayer in Level_0.tmx in Tiled and store these objects into a list
    final LevelObjectLayer? spawnPointsLayer = levelData.getObjectLayer('Spawnpoints');
    if(spawnPointsLayer == null) return;

    //if there is no Spawnpoint-layer the game can never the less run and does not crash / Nullcheck-Safety
    //then we go through the list and check for the class Player, which was also defined as an object in the Óbjectlayer
    //When we find that class we create our player and add it to the level in the defined spawnpoint - ! just says that it can be null
    for (final object in spawnPointsLayer.objects) {
      print("Spawning ${object.type} at (${object.x},{$object.y})");

      switch (object.type) {
        case 'Player':
        //player spawning

        case 'Collectable':
        //checking type for spawning


          //collectable spawning

          break;
        case "Saw":

          //saw rotates in the other direction

          break;
        case "Checkpoint":

          break;
        case "Enemy":


        default:
      }
    }*/
