const assert = require('node:assert');
const {test} = require('node:test');
const Parser = require('tree-sitter');

test('can parse an array element', () => {
  const parser = new Parser();
  parser.setLanguage(require('.'));
  const tree = parser.parse('set anAry(msg) "Hello, World!"\nputs $anAry(msg)\n');
  assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
});

test('braced expressions accept indented LF and CRLF continuations', () => {
  const parser = new Parser();
  parser.setLanguage(require('.'));
  for (const newline of ['\n', '\r\n']) {
    const tree = parser.parse(`if {1${newline}\\${newline}    + 2} {}${newline}`);
    assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
  }
});

test('braced expressions accept mixed ordinary and continued blank lines', () => {
  const parser = new Parser();
  parser.setLanguage(require('.'));
  for (const newline of ['\n', '\r\n']) {
    const tree = parser.parse(`if {${newline}\\${newline}${newline}1} {set hit yes}${newline}`);
    assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
  }
});

test('array indices accept newlines inside literal braces', () => {
  const parser = new Parser();
  parser.setLanguage(require('.'));
  const tree = parser.parse('puts $items({a\nb})\n');
  assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
});

test('braced math functions accept newlines before their opening parenthesis', () => {
  const parser = new Parser();
  parser.setLanguage(require('.'));
  for (const newline of ['\n', '\r\n']) {
    const tree = parser.parse(`if {sin${newline}(${newline}0 + 1${newline})} {}${newline}`);
    assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
  }
});
