import type { Catalog } from '../catalog/types.js'
import { findPart } from '../catalog/search.js'
import type { DartScan } from '../source/dart.js'
import { closestName, RULES, type Finding, type RawFinding } from './rules.js'

/** Every file of the package can be imported, and only those directly in `lib/` are meant to be. */
const INSIDE = /^package:([a-z0-9_]+)\/src\//
const LIBRARY = /^package:([a-z0-9_]+)\//

/** Checks one Dart file against the catalogue of the version it runs with. */
export function checkDartFile(scan: DartScan, catalog: Catalog): Finding[] {
  return [...checkImports(scan, catalog), ...checkWidgets(scan, catalog), ...checkClasses(scan, catalog), ...checkColors(scan)]
    .filter(({ rule, line }) => !scan.ignoredInFile.has(rule) && !scan.ignoredOnLine.get(line)?.has(rule))
    .map((finding) => ({ ...finding, severity: RULES[finding.rule].severity }))
    .sort((a, b) => a.line - b.line || a.column - b.column)
}

function librariesOf(catalog: Catalog): string[] {
  return [...new Set(Object.values(catalog.exports).flat())]
}

function checkImports(scan: DartScan, catalog: Catalog): RawFinding[] {
  const libraries = librariesOf(catalog)
  const main = libraries.find((library) => library === `package:${catalog.package}/${catalog.package}.dart`) ?? libraries[0]
  return scan.imports.flatMap(({ source, name, line }): RawFinding[] => {
    if (LIBRARY.exec(source)?.[1] !== catalog.package) return []
    if (INSIDE.test(source)) {
      const place = name === '*' ? main : (catalog.exports[name]?.[0] ?? main)
      return name === '*' || name === firstShown(scan, source, line)
        ? [{ rule: 'private-package', line, column: 1, message: `'${source}' is a file inside ${catalog.package}, which may move in any release. Import '${place}'.` }]
        : []
    }
    if (!libraries.includes(source)) {
      return name === '*' || name === firstShown(scan, source, line)
        ? [{ rule: 'unknown-export', line, column: 1, message: `${catalog.package} ${catalog.version} has no library '${source}'. Import '${main}'.` }]
        : []
    }
    if (name === '*') return []
    const places = catalog.exports[name]
    if (places?.includes(source)) return []
    const close = places ? undefined : closestName(name, catalog)
    const advice = places ? `Import it from '${places[0]}'.` : close ? `Did you mean ${close}?` : 'Look for another with `refraction search`.'
    return [{ rule: 'unknown-export', line, column: 1, message: `'${source}' ${catalog.version} does not export ${name}. ${advice}` }]
  })
}

/** A directive that shows several names is one mistake when its library is wrong, not one for each name. */
function firstShown(scan: DartScan, source: string, line: number): string | undefined {
  return scan.imports.find((imported) => imported.source === source && imported.line === line)?.name
}

/** The Refraction widgets to use for a Material or Cupertino one, best first. */
const WIDGETS: Record<string, string[]> = {
  ElevatedButton: ['RefractionButton'],
  FilledButton: ['RefractionButton'],
  OutlinedButton: ['RefractionButton'],
  TextButton: ['RefractionButton'],
  CupertinoButton: ['RefractionButton'],
  TextField: ['RefractionInput', 'RefractionTextarea'],
  TextFormField: ['RefractionInput', 'RefractionTextarea'],
  CupertinoTextField: ['RefractionInput', 'RefractionTextarea'],
  Checkbox: ['RefractionCheckbox'],
  CheckboxListTile: ['RefractionCheckbox'],
  CupertinoCheckbox: ['RefractionCheckbox'],
  Switch: ['RefractionSwitch'],
  SwitchListTile: ['RefractionSwitch'],
  CupertinoSwitch: ['RefractionSwitch'],
  Radio: ['RefractionRadioGroup', 'RefractionRadio'],
  RadioListTile: ['RefractionRadioGroup', 'RefractionRadio'],
  CupertinoRadio: ['RefractionRadioGroup', 'RefractionRadio'],
  Slider: ['RefractionSlider'],
  CupertinoSlider: ['RefractionSlider'],
  DropdownButton: ['RefractionSelect', 'RefractionDropdownMenu'],
  DropdownButtonFormField: ['RefractionSelect'],
  DropdownMenu: ['RefractionSelect', 'RefractionDropdownMenu'],
  PopupMenuButton: ['RefractionDropdownMenu'],
  AlertDialog: ['RefractionDialog'],
  SimpleDialog: ['RefractionDialog'],
  CupertinoAlertDialog: ['RefractionDialog'],
  BottomSheet: ['RefractionSheet'],
  SnackBar: ['RefractionToast'],
  Tooltip: ['RefractionTooltip'],
  TabBar: ['RefractionTabs'],
  SegmentedButton: ['RefractionSegmentedControl'],
  CupertinoSegmentedControl: ['RefractionSegmentedControl'],
  CupertinoSlidingSegmentedControl: ['RefractionSegmentedControl'],
  DataTable: ['RefractionDataTable'],
  PaginatedDataTable: ['RefractionDataTable'],
  BottomNavigationBar: ['RefractionBottomNav'],
  NavigationBar: ['RefractionBottomNav'],
  CupertinoTabBar: ['RefractionBottomNav'],
  ExpansionTile: ['RefractionAccordion', 'RefractionCollapsible'],
  ExpansionPanelList: ['RefractionAccordion'],
  SearchBar: ['RefractionSearchBar'],
  CupertinoSearchTextField: ['RefractionSearchBar'],
  Stepper: ['RefractionSteps', 'RefractionWizard'],
}

function checkWidgets(scan: DartScan, catalog: Catalog): RawFinding[] {
  return scan.calls.flatMap(({ name, line, column }): RawFinding[] => {
    const available = (WIDGETS[name] ?? []).filter((widget) => findPart(catalog, widget))
    if (!available.length) return []
    return [{ rule: 'raw-control', line, column, message: `${name} is a plain Flutter widget. Use ${available.join(' or ')}.`, use: available[0] }]
  })
}

function checkClasses(scan: DartScan, catalog: Catalog): RawFinding[] {
  return scan.classes.flatMap(({ name, line, column, exported }): RawFinding[] => {
    if (!exported || !findPart(catalog, name)) return []
    const message = `${name} has the same name as Refraction's. Use that one, or rename this if it does something else.`
    return [{ rule: 'shadowed-component', line, column, message, use: name }]
  })
}

function checkColors(scan: DartScan): RawFinding[] {
  return scan.colors.map(({ text, line, column }) => ({ rule: 'raw-color', line, column, message: `${text} is a fixed colour. Use a token, listed by \`refraction tokens\`.` }))
}
