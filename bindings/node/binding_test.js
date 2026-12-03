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

test('midword braces do not protect regexp command separators', () => {
  const parser = new Parser();
  parser.setLanguage(require('.'));
  for (const separator of ['\n', ';']) {
    const tree = parser.parse(`regexp a b{${separator}puts next}\n`);
    assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
    assert.strictEqual(tree.rootNode.namedChildCount, 2, tree.rootNode.toString());
    assert.strictEqual(tree.rootNode.namedChildren[1].childForFieldName('name').text, 'puts');
  }
  for (const source of [
    'if {1} {puts foo}\n',
    'proc test {} {regexp -nocase ^a{2}b AAb}\n',
  ]) {
    const tree = parser.parse(source);
    assert.strictEqual(tree.rootNode.hasError, false, tree.rootNode.toString());
  }
});
