const assert = require('node:assert');
const {test} = require('node:test');
const Parser = require('tree-sitter');

test('can parse an array element', () => {
  const parser = new Parser();
  parser.setLanguage(require('.'));
  const tree = parser.parse('set anAry(msg) "Hello, World!"\nputs $anAry(msg)\n');
  assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
});

test('literal parentheses do not protect command newlines', () => {
  const parser = new Parser();
  parser.setLanguage(require('.'));
  const tree = parser.parse('puts foo(bar\nputs baz)\n');
  assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
  assert.strictEqual(tree.rootNode.namedChildCount, 2, tree.rootNode.toString());
});

test('array indices accept literal semicolons after substitutions', () => {
  const parser = new Parser();
  parser.setLanguage(require('.'));
  const tree = parser.parse('puts $items("$key;tail")\nputs $items($key;tail)\n');
  assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
});
