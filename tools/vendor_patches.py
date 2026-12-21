"""The changes to Rive's sources (tools/vendor.sh calls this): python tools/vendor_patches.py <third_party folder>
1. Metal: Rive ships its first shaders compiled (.metallib), which needs a compiler that Xcode 26 and later install
   separately. Here the same shader text is compiled on the device at the start, as Rive already does for all its other shaders.
   Rive's fall-back shaders ("ubershaders") are left out with it, so shaderCompilationMode must be alwaysSynchronous.
2. A damaged file whose objects are each other's parents is refused. It hung the game. Two more kinds of damage crashed it."""
import pathlib, sys
T = pathlib.Path(sys.argv[1])


def edit(path, pairs):
    p = T / path
    s = p.read_text(encoding='utf-8')
    for old, new in pairs:
        if s.count(old) != 1: raise SystemExit(f'{path}: {s.count(old)} times: {old[:60]!r}')
        s = s.replace(old, new)
    p.write_text(s, encoding='utf-8', newline='\n')


f = 'rive/renderer/src/metal/render_context_metal_impl.mm'
s = (T / f).read_text(encoding='utf-8')
a = s.index('#include "generated/shaders/rive_pls_ios.metallib.c"')
a = s.rindex('#if', 0, a)
b = s.index('#include "generated/shaders/rive_pls_macosx.metallib.c"')
b = s.index('#endif', b) + len('#endif')
heads = ['metal', 'constants', 'flush_uniforms', 'common', 'color_ramp', 'bezier_utils', 'tessellate_common', 'tessellate', 'draw_path_common', 'render_atlas']
inc = '// GMRive: tools/vendor_patches.py\n' + ''.join(f'#include "generated/shaders/{h}.glsl.hpp"\n' for h in heads)   # they open a namespace themselves
s = s[:a] + s[b:]
a = s.index('  dispatch_data_t metallibData = dispatch_data_create(')
b = s.index('  m_colorRampPipeline = std::make_unique<ColorRampPipeline>(')
s = s[:a] + '''  m_plsPrecompiledLibrary = GMRiveLibrary(m_gpu, 0);
  if (m_plsPrecompiledLibrary == nil)
  {
    return;
  }

''' + s[b:]
fn = '''
// GMRive: tools/vendor_patches.py. 0: colour ramps, 1: tessellation, 2: the atlas of feathers
static id<MTLLibrary> GMRiveLibrary(id<MTLDevice> gpu, int which)
{
  namespace g = rive::gpu::glsl;
  NSMutableString* source = [NSMutableString
      stringWithString:@"#define " GLSL_VERTEX "\\n#define " GLSL_FRAGMENT "\\n"];
  if (which == 2)
  {
    [source appendString:@"#define " GLSL_ENABLE_INSTANCE_INDEX
                          "\\n#define " GLSL_DRAW_PATH
                          "\\n#define " GLSL_DRAW_INTERIOR_TRIANGLES
                          "\\n#define " GLSL_ENABLE_FEATHER
                          "\\n#define " GLSL_FEATHER_ATLAS_BLIT
                          "\\n#define " GLSL_ATLAS_FEATHERED_FILL
                          "\\n#define " GLSL_ATLAS_FEATHERED_STROKE "\\n"];
  }
  [source appendFormat:@"%s\\n%s\\n%s\\n%s\\n", g::metal, g::constants, g::flush_uniforms, g::common];
  if (which == 0)
  {
    [source appendFormat:@"%s\\n", g::color_ramp];
  }
  else if (which == 1)
  {
    [source appendFormat:@"%s\\n%s\\n%s\\n", g::bezier_utils, g::tessellate_common, g::tessellate];
  }
  else
  {
    [source appendFormat:@"%s\\n%s\\n", g::draw_path_common, g::render_atlas];
  }
  MTLCompileOptions* options = [MTLCompileOptions new];
#if defined(RIVE_IOS) || defined(RIVE_IOS_SIMULATOR)
  options.languageVersion = MTLLanguageVersion2_2;
#else
  options.languageVersion = MTLLanguageVersion2_3;
#endif
  options.fastMathEnabled = YES;
  options.preserveInvariance = YES;
  NSError* err = nil;
  id<MTLLibrary> library = [gpu newLibraryWithSource:source options:options error:&err];
  if (library == nil)
  {
    NSLog(@"RIVE: shader library %i: %@", which, err != nil ? err.localizedDescription : @"<nil>");
  }
  return library;
}

'''
i = s.index('namespace rive::gpu')
s = s[:i] + inc + '\n' + fn.lstrip('\n') + s[i:]
s = s.replace('''std::make_unique<TessellatePipeline>(
      m_gpu, m_plsPrecompiledLibrary);''', '''std::make_unique<TessellatePipeline>(
      m_gpu, GMRiveLibrary(m_gpu, 1));''')
s = s.replace('''  if (m_platformFeatures.supportsRasterOrderingMode)
  {
    for (auto drawType :''', '''  if (false) // GMRive: no compiled library
  {
    for (auto drawType :''')
a = s.index('    m_featherAtlasFillPipeline = std::make_unique<FeatherAtlasPipeline>(')
t = s[a:].replace('m_plsPrecompiledLibrary,', 'atlasLibrary,', 2)
s = s[:a] + '    id<MTLLibrary> atlasLibrary = GMRiveLibrary(m_gpu, 2);\n' + t
assert s.count('GMRiveLibrary(m_gpu, 1)') == 1 and s.count('if (false) // GMRive') == 1 and s.count('atlasLibrary,') == 2
(T / f).write_text(s, encoding='utf-8', newline='\n')
print('patched', f)

edit('rive/src/component.cpp', [('  m_Parent = context->resolve(parentId())->as<ContainerComponent>();\n  m_Parent->addChild(this);\n', '  m_Parent = context->resolve(parentId())->as<ContainerComponent>();\n  // GMRive: tools/vendor_patches.py. A damaged file can have a circle of parents, which hung the game\n  for (ContainerComponent* p = m_Parent; p != nullptr; p = p->parent())\n  {\n    if (p == this)\n    {\n      m_Parent = nullptr;\n      return StatusCode::InvalidObject;\n    }\n  }\n  m_Parent->addChild(this);\n')])
print('patched rive/src/component.cpp')

edit('rive/src/animation/state_machine.cpp', [('  for (auto& object : m_Inputs)\n  {\n    if (!keepLoading(', '  for (auto& object : m_Inputs)\n  {\n    // GMRive: tools/vendor_patches.py. A damaged file can leave a hole here\n    if (object == nullptr)\n    {\n      return StatusCode::InvalidObject;\n    }\n    if (!keepLoading(')])
print('patched rive/src/animation/state_machine.cpp')

edit('rive/src/animation/keyed_property.cpp', [('  assert(!m_keyFrames.empty());\n', '  // GMRive: tools/vendor_patches.py. A damaged file can have a property without key frames\n  if (m_keyFrames.empty())\n  {\n    return;\n  }\n')])
print('patched rive/src/animation/keyed_property.cpp')
