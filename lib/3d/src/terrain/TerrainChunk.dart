
import 'package:flame/components.dart' hide Vector3;
import 'package:mpg_achievements_app/3d/src/terrain/DensityGrid.dart';
import 'package:mpg_achievements_app/3d/src/terrain/MeshData.dart';
import 'package:mpg_achievements_app/3d/src/terrain/marching_cubes.dart';
import 'package:thermion_dart/thermion_dart.dart' hide Vector3;
import 'package:vector_math/vector_math_64.dart';
import '../game.dart';


class TerrainChunk extends Component {
  // origin, cells, voxelSize, density: given in the constructor
  final int cells;
  final Vector3 origin;
  final double voxelSize;
  final double Function(Vector3 v) density;

  ThermionAsset? _terrain;


  TerrainChunk({super.children, super.priority, super.key, required this.cells, required this.origin, required this.voxelSize, required this.density});


  @override
  Future<void> onLoad() async {
    final DensityGrid grid = DensityGrid.sampleGrid(cells, origin, voxelSize, density);
    final MeshData mesh = marchGrid(grid, origin, voxelSize);
    // Geometry + material + thermion!.createGeometry(...)

    final Geometry geometry = Geometry(
      Float32List.fromList(mesh.vertices),
      mesh.indices,
      normals: Float32List.fromList(mesh.normals),
      colors: Float32List.fromList(mesh.colors),
    );
    final MaterialInstance material = await FilamentApp.instance!
        .createUbershaderMaterialInstance(hasVertexColors: true);
   _terrain =
    await thermion!.createGeometry(geometry, materialInstances: [material]);


  }


  @override
  void onRemove() {
    if (_terrain != null) {
      thermion?.removeFromScene(_terrain!);
      thermion?.destroyAsset(_terrain!);
    }
    super.onRemove();
  }
}

