#!/usr/bin/env python3
"""Regression checks for what the source scans share, and for the symbol scan."""

import contextlib
import importlib
import io
from pathlib import Path
import tempfile
import unittest

from source_scan import (CORE, app_swift, calls_only, camel, code_lines, frontend_test,
                         production_text, report, strip_comments, test_modules)

REPOSITORY = Path(__file__).resolve().parent.parent


class SourceSelectionTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix='spectra-source-scan-')
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)

    def write(self, name, text):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
        return path

    def test_ordinary_module_children_use_the_module_directory(self):
        parent = self.write('api/foo.rs', '#[cfg(test)]\nmod checks;\npub fn production() {}\n')
        child = self.write('api/foo/checks.rs', 'const COPY: &str = "fixture";\n')
        declared = test_modules([parent])
        self.assertIn(child, declared)
        self.assertIn(self.root / 'api/foo/checks/mod.rs', declared)
        self.assertNotIn(self.root / 'api/checks.rs', declared)
        self.assertEqual(production_text(child, declared), '')
        self.assertIn('pub fn production()', production_text(parent, declared))

    def test_root_and_mod_files_use_the_containing_directory(self):
        for name in ('lib.rs', 'main.rs', 'nested/mod.rs'):
            with self.subTest(source=name):
                parent = self.write(name, '#[cfg(test)]\nmod checks;\n')
                declared = test_modules([parent])
                self.assertIn(parent.parent / 'checks.rs', declared)
                self.assertIn(parent.parent / 'checks/mod.rs', declared)

    def test_explicit_path_is_relative_to_the_containing_directory(self):
        for name in ('lib.rs', 'main.rs', 'api/foo.rs', 'nested/mod.rs'):
            for attributes in ('#[cfg(test)]\n#[path = "fixture_file.rs"]',
                               '#[path = "fixture_file.rs"]\n#[cfg(test)]'):
                with self.subTest(source=name, attributes=attributes):
                    parent = self.write(name, attributes + '\nmod checks;\n')
                    declared = test_modules([parent])
                    self.assertEqual(declared, {parent.parent / 'fixture_file.rs'})

    @unittest.skipIf(CORE is None, 'needs SPECTRA, a spectra-core checkout')
    def test_actual_substrate_tests_are_declared(self):
        parent = (REPOSITORY / CORE / 'core/src/api/substrate_json_rpc/mod.rs').resolve()
        child = (REPOSITORY / CORE / 'core/src/api/tests/substrate_json_rpc.rs').resolve()
        declared = test_modules([parent])
        self.assertIn(child, declared)
        self.assertEqual(production_text(child, declared), '')

    def test_inline_tests_do_not_hide_later_production(self):
        path = self.write('foo.rs', 'pub fn before() {}\n#[cfg(test)]\nmod checks {\n'
                          '    fn fixture() { let copy = "fixture"; }\n}\npub fn after() {}\n')
        text = production_text(path, set())
        self.assertIn('pub fn before()', text)
        self.assertIn('pub fn after()', text)
        self.assertNotIn('fixture', text)

    def test_rust_test_functions_do_not_hide_later_production(self):
        path = self.write('foo.rs', '#[test]\nfn fixture() {}\n'
                          '#[tokio::test]\nasync fn other_fixture() {}\npub fn after() {}\n')
        text = production_text(path, set())
        self.assertIn('pub fn after()', text)
        self.assertNotIn('fixture', text)

    def test_runtime_diagnostic_self_tests_remain_production(self):
        path = self.write('diagnostics/self_tests.rs', 'pub fn run() { let copy = "runtime"; }\n')
        self.assertIn('runtime', production_text(path, set()))

    def test_frontend_test_source_roots_do_not_produce_shipped_copy(self):
        path = self.write('tests/Fixture.swift', 'fixture copy')
        self.assertTrue(frontend_test(path))
        self.assertEqual(production_text(path, set()), '')
        path = self.write('app/Screen.swift', 'production copy')
        self.assertFalse(frontend_test(path))
        self.assertEqual(production_text(path, set()), 'production copy')


class AppSwiftTests(unittest.TestCase):
    def test_lists_the_app_without_its_tests_or_generated_bindings(self):
        with contextlib.chdir(REPOSITORY):
            paths = app_swift()
        self.assertIn(Path('app/App/WalletServiceBridge.swift'), paths)
        self.assertFalse([path for path in paths if path.parts[0] in {'tests', 'core-apple'}])
        self.assertEqual(paths, sorted(paths))


class CallTextTests(unittest.TestCase):
    def test_camel_follows_uniffi(self):
        self.assertEqual(camel('core_wallet_state'), 'coreWalletState')
        self.assertEqual(camel('new'), 'new')

    def test_comments_are_not_code(self):
        text = 'a()\n  // b()\n/// c()\n/* d()\n e() */ f()\nlet x = 1 // g()\n'
        stripped = strip_comments(text)
        for gone in ('b()', 'c()', 'd()', 'e()'):
            self.assertNotIn(gone, stripped)
        # Only whole-line comments go: a trailing one stays.
        for kept in ('a()', 'f()', 'g()'):
            self.assertIn(kept, stripped)

    def test_code_lines_keep_their_numbers_and_their_literals(self):
        text = '/* a\n b */ let url = "https://a" // "gone"\nlet c = "\\"//"\n'
        self.assertEqual(list(code_lines(text)), [
            (1, ''), (2, ' let url = "https://a" '), (3, 'let c = "\\"//"'), (4, '')])

    def test_declarations_and_imports_are_not_calls(self):
        rust = calls_only('use crate::wallet::load;\npub use x::y;\npub fn load() {}\n'
                          'fn main() { load(); }\n', 'fn')
        self.assertNotIn('wallet', rust)
        self.assertNotIn('x::y', rust)
        self.assertNotIn('fn load', rust)
        self.assertNotIn('fn main', rust)
        self.assertIn('load();', rust)
        swift = calls_only('func refresh() { reload() }\n', 'func')
        self.assertNotIn('refresh', swift)
        self.assertIn('reload()', swift)


class SymbolTests(unittest.TestCase):
    LISTED = {'symbols': {'bell': '2019', 'key': '2020', 'wallet': '2024', 'keys': '2024.3'},
              'year_to_release': {'2019': {'iOS': '13.0', 'macOS': '11.0'}, '2020': {'iOS': '14.0', 'macOS': '11.0'},
                                  '2023': {'iOS': '17.0', 'macOS': '14.0'}, '2024': {'iOS': '18.0', 'macOS': '15.0'},
                                  '2024.3': {'iOS': '18.4', 'macOS': '15.4'}}}

    def setUp(self):
        self.symbols = importlib.import_module('symbol-availability').Symbols(self.LISTED)

    def problems(self, text):
        return [problem for _, problem in self.symbols.problems(text, (2023,))]

    def test_the_floor_is_what_both_systems_have(self):
        self.assertEqual(self.symbols.newest(iOS=(17, 0), macOS=(14, 0)), (2023,))
        self.assertEqual(self.symbols.newest(iOS=(18, 4), macOS=(14, 0)), (2023,))
        self.assertEqual(self.symbols.newest(iOS=(18, 1)), (2024,))

    def test_a_symbol_is_held_to_the_oldest_system(self):
        self.assertEqual(self.problems('Image(systemName: "bell") // "wallet"\nlet title = "Wallet"\n'), [])
        self.assertEqual(self.problems('case .own: "wallet"\n'), ['"wallet" needs iOS 18.0 or macOS 15.0'])

    def test_a_newer_symbol_and_its_stand_in_are_held_to_theirs(self):
        self.assertEqual(self.problems('since18("wallet", before: "bell")\n'), [])
        self.assertEqual(self.problems('since18("keys", before: "key")\n'), ['"keys" is newer than iOS 18'])
        self.assertEqual(self.problems('since18("wallet", before: "bel")\n'), ['"bel" is not a symbol'])
        self.assertEqual(self.problems('since18("wallet", before: "keys")\n'), ['"keys" needs iOS 18.4 or macOS 15.4'])

    def test_a_name_no_symbol_has_is_refused(self):
        for line in ('Label("Keys", systemImage: "kye")', 'Image(systemName: isOn ? "bell" : "kye")',
                     'case .own: "key.badge.kye"', 'link("Keys", "key.badge.kye", .keys)', 'since18("kye", before: "key")'):
            with self.subTest(line=line):
                self.assertEqual([problem.split()[1:] for problem in self.problems(line)], [['is', 'not', 'a', 'symbol']])

    def test_another_kind_of_dotted_name_is_no_symbol(self):
        for line in ('AppLocalization.string("key.title")', '.accessibilityIdentifier("key.row")', '.id("key.row")',
                     'static let id = "key.row"', 'let queue = "app.key"', 'Image(systemName: "\\(count).circle")'):
            with self.subTest(line=line):
                self.assertEqual(self.problems(line), [])


class ReportTests(unittest.TestCase):
    def report(self, findings):
        output = io.StringIO()
        with contextlib.redirect_stdout(output):
            status = report(findings, f'{len(findings)} finding(s)')
        return status, output.getvalue()

    def test_findings_fail_the_scan(self):
        self.assertEqual(self.report(['  a', '  b']), (1, '  a\n  b\n\n  2 finding(s)\n'))

    def test_nothing_found_passes(self):
        self.assertEqual(self.report([]), (0, '\n  0 finding(s)\n'))


if __name__ == '__main__':
    unittest.main()
