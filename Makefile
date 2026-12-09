.PHONY: ci ci-coverage install build test typecheck lint audit storybook build-packages test-coverage

# Run all core checks sequentially/parallel optimally
ci: test-visual-evidence
	pnpm turbo run lint typecheck test build

ci-coverage:
	pnpm turbo run lint typecheck test:coverage build

install:
	pnpm install --frozen-lockfile

build:
	pnpm turbo run build --continue

build-packages:
	pnpm turbo run build --filter='./packages/*' --continue

test:
	pnpm turbo run test --continue

test-coverage:
	pnpm turbo run test --continue -- --coverage

typecheck:
	pnpm turbo run typecheck --continue

lint:
	pnpm turbo run lint --continue

# Fails on any high or critical advisory. package.json's pnpm.auditConfig.ignoreGhsas lists the
# advisories accepted on purpose, each with its reason here:
# - GHSA-mrhx-c7xc-m3w5 (zod < 4.6.6): lost-pixel 3.22.0, its latest release, pins zod 3.23.8
#   exactly and no zod 3 is patched. It only parses this repository's own lost-pixel config in
#   CI. Remove the ignore when lost-pixel moves to zod 4; zod 4 itself is pinned to 4.6.7.
audit:
	pnpm audit --audit-level high

storybook:
	pnpm build-storybook
	pnpm build-storybook:astro

.PHONY: test-visual-evidence
test-visual-evidence:
	python3 scripts/visual-evidence.test.py
