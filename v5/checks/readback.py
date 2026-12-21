"""Open the editable fifth edition sources in Blender without saving changes."""
import pathlib
import sys

import bpy

root = pathlib.Path(sys.argv[sys.argv.index('--') + 1]).resolve()
required = {
    'WangjiangFull', 'Wangjiang', 'ClubFloor', 'Breaker', 'Neighbours',
    'HarborFreight', 'AdjustableIron', 'HarbourStreet', 'BayMarket',
    'BreakwaterClub', 'BreakerBay',
}
files = sorted(root.glob('*.blend'))
absent = required.difference(path.stem for path in files)
assert not absent, f'Missing models in {root}: {sorted(absent)}'
for path in files:
    stem = path.stem
    bpy.ops.wm.open_mainfile(filepath=str(path), load_ui=False, use_scripts=False)
    scene = bpy.context.scene
    meshes = [ob for ob in scene.objects if ob.type=='MESH']
    faces = sum(len(ob.data.polygons) for ob in meshes)
    assert meshes and faces, f'{stem}: no mesh faces'
    assert all(o.library is None for o in scene.objects), f'{stem}: linked objects'
    missing = [
        im.filepath for im in bpy.data.images
        if im.source == 'FILE' and im.filepath and not im.packed_file
        and not pathlib.Path(bpy.path.abspath(im.filepath)).is_file()
    ]
    assert not missing, f'{stem}: missing textures {missing}'
    if stem == 'WangjiangFull':
        assert len(bpy.data.collections['07  海湾力量俱乐部'].objects) > 200
        assert len(bpy.data.collections['08  场馆外墙与屋顶 · 隐藏后可看室内'].objects) == 2
        assert len(scene.objects) > 640
    print('READBACK_PASS', stem, len(scene.objects), len(meshes), faces, flush=True)
