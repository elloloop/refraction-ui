import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import { embedCli } from '@refraction-ui/cli/embed';
import { colors } from '@refraction-ui/tailwind-config';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const distDir = path.join(__dirname, 'dist');
const rootPackagesDir = path.resolve(__dirname, '..');

// 1. Clear and recreate dist
if (fs.existsSync(distDir)) {
  fs.rmSync(distDir, { recursive: true, force: true });
}
fs.mkdirSync(distDir, { recursive: true });

// 2. Resolve all workspace dependencies recursively
const workspaceDepsToCopy = new Set();
// Needed to build this package, not to use it.
const BUILD_ONLY = new Set(['cli', 'tailwind-config']);

function resolveWorkspaceDeps(pkgDir) {
  const pkgJsonPath = path.join(pkgDir, 'package.json');
  if (!fs.existsSync(pkgJsonPath)) return;
  
  const pkgJson = JSON.parse(fs.readFileSync(pkgJsonPath, 'utf-8'));
  const allDeps = { ...pkgJson.dependencies, ...pkgJson.devDependencies, ...pkgJson.peerDependencies };
  
  for (const dep of Object.keys(allDeps)) {
    if (dep.startsWith('@refraction-ui/')) {
      const folderName = dep.replace('@refraction-ui/', '');
      if (!workspaceDepsToCopy.has(folderName) && !BUILD_ONLY.has(folderName)) {
        workspaceDepsToCopy.add(folderName);
        resolveWorkspaceDeps(path.join(rootPackagesDir, folderName));
      }
    }
  }
}

resolveWorkspaceDeps(__dirname);

// 3. Copy files for each workspace dependency
const copiedPackages = Array.from(workspaceDepsToCopy);

function copyDir(src, dest) {
  if (!fs.existsSync(src)) return;
  fs.mkdirSync(dest, { recursive: true });
  const entries = fs.readdirSync(src, { withFileTypes: true });

  for (let entry of entries) {
    const srcPath = path.join(src, entry.name);
    const destPath = path.join(dest, entry.name);

    if (entry.isDirectory()) {
      copyDir(srcPath, destPath);
    } else {
      fs.copyFileSync(srcPath, destPath);
    }
  }
}

for (const folderName of copiedPackages) {
  const srcPath = path.join(rootPackagesDir, folderName, 'src');
  const destPath = path.join(distDir, folderName);

  if (fs.existsSync(srcPath)) {
    copyDir(srcPath, destPath);
  }
}

// 4. Rewrite imports in all copied files

// Resolve a `@refraction-ui/<pkg>[/<subpath>]` specifier to the copied
// source. A bare specifier maps to the package's `index.ts`; a subpath
// (e.g. `@refraction-ui/analytics-sink-posthog/replay`) maps to the
// same-named source file (`replay.ts`) so optional entry points stay
// embedded instead of leaking a private package reference.
// `relativeToDist` is the importing file's relative path back to dist/.
function resolveSpecifier(relativeToDist, spec) {
  const slash = spec.indexOf('/');
  const folder = slash === -1 ? spec : spec.slice(0, slash);
  if (!copiedPackages.includes(folder)) return null;
  const subpath = slash === -1 ? 'index' : spec.slice(slash + 1);
  const rel =
    relativeToDist === ''
      ? `./${folder}/${subpath}.ts`
      : `${relativeToDist}/${folder}/${subpath}.ts`;
  return rel;
}

function rewriteImports(dir) {
  const entries = fs.readdirSync(dir, { withFileTypes: true });

  for (let entry of entries) {
    const fullPath = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      rewriteImports(fullPath);
    } else if (fullPath.endsWith('.ts') || fullPath.endsWith('.tsx') || fullPath.endsWith('.astro')) {
      let content = fs.readFileSync(fullPath, 'utf-8');

      // Calculate relative depth to the base dist directory
      const relativeToDist = path.relative(path.dirname(fullPath), distDir);

      // Rewrite static imports
      content = content.replace(/from\s+['"]@refraction-ui\/([^'"]+)['"]/g, (match, pkgName) => {
        const rel = resolveSpecifier(relativeToDist, pkgName);
        return rel ? `from '${rel}'` : match;
      });

      // Rewrite dynamic imports
      content = content.replace(/import\s*\(\s*['"]@refraction-ui\/([^'"]+)['"]\s*\)/g, (match, pkgName) => {
        const rel = resolveSpecifier(relativeToDist, pkgName);
        return rel ? `import('${rel}')` : match;
      });

      // Add missing extensions to self-referential relative exports
      if (entry.name === 'index.ts') {
         content = content.replace(/export\s+\*\s+from\s+['"](\.\/[^'"]+)['"]/g, (match, target) => {
            if (target.endsWith('.ts') || target.endsWith('.astro') || target.endsWith('.tsx')) return match;
            
            const targetName = target.endsWith('.js') ? target.slice(0, -3).replace('./', '') : target.replace('./', '');
            const dir = path.dirname(fullPath);
            
            // For target ending with .js, we strictly rewrite to .ts since we know it mapped to TS
            if (target.endsWith('.js')) {
               return `export * from '${target.slice(0, -3)}.ts'`;
            }
            
            if (fs.existsSync(path.join(dir, targetName + '.astro'))) {
               // Must rewrite to default export for .astro
               const nameParts = targetName.replace(/^astro-/, '').split('-');
               const camelName = nameParts.map(s => s.charAt(0).toUpperCase() + s.slice(1)).join('');
               return `export { default as ${camelName} } from '${target}.astro'`;
            } else if (fs.existsSync(path.join(dir, targetName + '.ts'))) {
               return `export * from '${target}.ts'`;
            } else if (fs.existsSync(path.join(dir, targetName + '.tsx'))) {
               return `export * from '${target}.tsx'`;
            }
            return match;
         });
      }

      fs.writeFileSync(fullPath, content);
    }
  }
}

rewriteImports(distDir);

// 5. Generate index.ts for the meta-package from the hand-maintained source
//    entry. src/index.ts is the single source of truth for the meta's public
//    surface — including the selective re-exports that resolve cross-package
//    name collisions (TS2308) — so the shipped entry mirrors it with every
//    `@refraction-ui/*` specifier rewritten to the embedded copy.
const srcIndex = fs.readFileSync(path.join(__dirname, 'src', 'index.ts'), 'utf-8');
const indexContent =
  '// Auto-generated meta-package index (from src/index.ts — edit that file, not this one)\n' +
  srcIndex.replace(/from\s+['"]@refraction-ui\/([^'"]+)['"]/g, (match, pkgName) => {
    const rel = resolveSpecifier('', pkgName);
    return rel ? `from '${rel}'` : match;
  });
fs.writeFileSync(path.join(distDir, 'index.ts'), indexContent);

// 6. Verify all re-exports resolve
for (const folderName of copiedPackages) {
  const indexTsPath = path.join(distDir, folderName, 'index.ts');
  if (fs.existsSync(indexTsPath)) {
    const content = fs.readFileSync(indexTsPath, 'utf8');
    
    // Check wildcard exports
    const importMatches = [...content.matchAll(/export \\* from '([^']+)'/g)];
    for (const match of importMatches) {
       const target = match[1];
       const targetPath = path.resolve(path.dirname(indexTsPath), target);
       if (!fs.existsSync(targetPath)) {
         console.error(`Missing file extension in ${folderName}/index.ts: ${target}`);
         process.exit(1);
       }
    }
    
    // Check named exports
    const namedMatches = [...content.matchAll(/export \\{.*\\} from '([^']+)'/g)];
    for (const match of namedMatches) {
       const target = match[1];
       const targetPath = path.resolve(path.dirname(indexTsPath), target);
       if (!fs.existsSync(targetPath)) {
         console.error(`Missing file extension in ${folderName}/index.ts: ${target}`);
         process.exit(1);
       }
    }
  }
}

console.log('Astro meta-package built successfully. Copied packages:', copiedPackages.length);

// 7. Ship the default theme, the same one the React package has.
const stylesheet = path.join(rootPackagesDir, 'react-meta', 'src', 'styles.css');
fs.copyFileSync(stylesheet, path.join(distDir, 'styles.css'));
// The stylesheet asks for its fonts beside itself.
fs.cpSync(path.join(path.dirname(stylesheet), 'fonts'), path.join(distDir, 'fonts'), { recursive: true });

// 8. Put the `refraction` command and this version's catalogue into cli/.
const { name, version } = JSON.parse(fs.readFileSync(path.join(__dirname, 'package.json'), 'utf-8'));
const catalog = embedCli({
  packageDir: __dirname,
  framework: 'astro',
  package: name,
  version,
  entries: { [name]: path.join(distDir, 'index.ts') },
  docsDir: path.resolve(rootPackagesDir, '..', 'docs-site', 'src', 'app', 'components'),
  docsUrl: 'https://elloloop.github.io/refraction-ui',
  stylesheet,
  colors,
  // The build copies each component and, under the same name, its headless core into dist.
  codeOf: (origin) => [path.join(distDir, origin), path.join(distDir, origin.replace(/^astro-/, ''))],
  guidesDir: path.join(rootPackagesDir, 'cli', 'guides'),
  // There is no Astro code for a layout, so the command shows React's and says so.
  layoutsDir: path.resolve(rootPackagesDir, '..', 'docs-site', 'src', 'app', 'layouts'),
});
console.log(`Embedded the refraction command with ${catalog.components.length} components and ${catalog.guides.length} guides.`);
